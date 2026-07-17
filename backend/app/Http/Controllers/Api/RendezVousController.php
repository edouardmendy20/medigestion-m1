<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\RendezVousAnnule;
use App\Mail\RendezVousConfirme;
use App\Mail\RendezVousModifie;
use App\Models\Medecin;
use App\Models\Patient;
use App\Models\RendezVous;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Validator;

class RendezVousController extends Controller
{
    /**
     * Lister les RDV (filtré selon le rôle)
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $query = RendezVous::with(['patient.user', 'medecin.user']);

        switch ($user->role) {
            case 'Admin':
            case 'Secretaire':
                // Voir tous les RDV
                break;
            case 'Medecin':
                $medecin = Medecin::where('user_id', $user->id)->first();
                if ($medecin) {
                    $query->where('medecin_id', $medecin->id);
                }
                break;
            case 'Patient':
                $patient = Patient::where('user_id', $user->id)->first();
                if ($patient) {
                    $query->where('patient_id', $patient->id);
                }
                break;
        }

        // Filtres optionnels
        if ($request->has('statut')) {
            $query->where('statut', $request->statut);
        }
        if ($request->has('date')) {
            $query->where('date_reservation', $request->date);
        }
        if ($request->has('medecin_id') && in_array($user->role, ['Admin', 'Secretaire'])) {
            $query->where('medecin_id', $request->medecin_id);
        }

        $rendezVous = $query->orderBy('date_reservation', 'desc')
            ->orderBy('heure_debut', 'asc')
            ->paginate(20);

        return response()->json($rendezVous);
    }

    /**
     * Vérifier les chevauchements
     */
    private function verifierChevauchement($medecinId, $date, $heureDebut, $heureFin, $excludeId = null)
    {
        $query = RendezVous::where('medecin_id', $medecinId)
            ->where('date_reservation', $date)
            ->whereIn('statut', ['En attente', 'Confirmé'])
            ->where(function ($q) use ($heureDebut, $heureFin) {
                $q->where(function ($q2) use ($heureDebut, $heureFin) {
                    $q2->where('heure_debut', '<', $heureFin)
                       ->where('heure_fin', '>', $heureDebut);
                });
            });

        if ($excludeId) {
            $query->where('id', '!=', $excludeId);
        }

        return $query->exists();
    }

    /**
     * Créer un RDV (patient ou secrétaire)
     */
    public function store(Request $request)
    {
        $user = $request->user();

        $validator = Validator::make($request->all(), [
            'medecin_id' => 'required|exists:medecins,id',
            'date_reservation' => 'required|date|after_or_equal:today',
            'heure_debut' => 'required|date_format:H:i',
            'motif' => 'nullable|string|max:500',
            'patient_id' => 'required_if:role,Admin,Secretaire|exists:patients,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Déterminer le patient
        if (in_array($user->role, ['Admin', 'Secretaire'])) {
            $patientId = $request->patient_id;
        } else {
            $patient = Patient::where('user_id', $user->id)->first();
            if (!$patient) {
                return response()->json(['message' => 'Profil patient introuvable.'], 404);
            }
            $patientId = $patient->id;
        }

        // Calculer l'heure de fin (30 min par défaut)
        $heureDebut = $request->heure_debut;
        $heureFin = Carbon::parse($heureDebut)->addMinutes(30)->format('H:i');

        // Vérifier le chevauchement
        if ($this->verifierChevauchement($request->medecin_id, $request->date_reservation, $heureDebut, $heureFin)) {
            return response()->json([
                'message' => 'Ce créneau est déjà réservé. Veuillez en choisir un autre.'
            ], 409);
        }

        // Créer le RDV
        $rdv = RendezVous::create([
            'patient_id' => $patientId,
            'medecin_id' => $request->medecin_id,
            'date_reservation' => $request->date_reservation,
            'heure_debut' => $heureDebut,
            'heure_fin' => $heureFin,
            'motif' => $request->motif,
            'statut' => 'Confirmé',
        ]);

        $rdv->load(['patient.user', 'medecin.user']);

        // Envoyer email de confirmation
        try {
            Mail::to($rdv->patient->user->email)->send(new RendezVousConfirme($rdv));
        } catch (\Exception $e) {
            // Log l'erreur sans bloquer
        }

        return response()->json([
            'message' => 'Rendez-vous créé avec succès.',
            'rendez_vous' => $rdv,
        ], 201);
    }

    /**
     * Afficher un RDV
     */
    public function show(RendezVous $rendezVou)
    {
        $rendezVou->load(['patient.user', 'medecin.user']);
        return response()->json($rendezVou);
    }

    /**
     * Modifier un RDV
     */
    public function update(Request $request, RendezVous $rendezVou)
    {
        $user = $request->user();

        // Vérifier les droits
        if ($user->role === 'Patient') {
            $patient = Patient::where('user_id', $user->id)->first();
            if ($rendezVou->patient_id !== $patient->id) {
                return response()->json(['message' => 'Non autorisé.'], 403);
            }
            // Un patient ne peut modifier que le motif, la date et l'heure
            $validator = Validator::make($request->all(), [
                'date_reservation' => 'sometimes|date|after_or_equal:today',
                'heure_debut' => 'sometimes|date_format:H:i',
                'motif' => 'nullable|string|max:500',
            ]);
        } else {
            // Admin, Secrétaire, Médecin peuvent tout modifier
            $validator = Validator::make($request->all(), [
                'date_reservation' => 'sometimes|date|after_or_equal:today',
                'heure_debut' => 'sometimes|date_format:H:i',
                'motif' => 'nullable|string|max:500',
                'statut' => 'sometimes|in:En attente,Confirmé,Honoré,Annulé',
                'notes' => 'nullable|string',
            ]);
        }

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $data = $request->only(['motif', 'statut', 'notes']);

        // Si changement de date/heure
        if ($request->has('date_reservation')) {
            $data['date_reservation'] = $request->date_reservation;
        }
        if ($request->has('heure_debut')) {
            $data['heure_debut'] = $request->heure_debut;
            $data['heure_fin'] = Carbon::parse($request->heure_debut)->addMinutes(30)->format('H:i');
        }

        // Vérifier chevauchement si changement date/heure
        $date = $data['date_reservation'] ?? $rendezVou->date_reservation;
        $debut = $data['heure_debut'] ?? $rendezVou->heure_debut;
        $fin = $data['heure_fin'] ?? $rendezVou->heure_fin;

        if ($request->has('date_reservation') || $request->has('heure_debut')) {
            if ($this->verifierChevauchement($rendezVou->medecin_id, $date, $debut, $fin, $rendezVou->id)) {
                return response()->json([
                    'message' => 'Ce créneau est déjà réservé.'
                ], 409);
            }
        }

        $rendezVou->update($data);
        $rendezVou->load(['patient.user', 'medecin.user']);

        // Envoyer email de modification
        try {
            Mail::to($rendezVou->patient->user->email)->send(new RendezVousModifie($rendezVou));
        } catch (\Exception $e) {
            // Log l'erreur sans bloquer
        }

        return response()->json([
            'message' => 'Rendez-vous mis à jour.',
            'rendez_vous' => $rendezVou,
        ]);
    }

    /**
     * Annuler un RDV
     */
    public function destroy(Request $request, RendezVous $rendezVou)
    {
        $user = $request->user();

        // Vérifier les droits
        if ($user->role === 'Patient') {
            $patient = Patient::where('user_id', $user->id)->first();
            if ($rendezVou->patient_id !== $patient->id) {
                return response()->json(['message' => 'Non autorisé.'], 403);
            }
        }

        // Annulation = changement de statut
        $rendezVou->update(['statut' => 'Annulé']);
        $rendezVou->load(['patient.user', 'medecin.user']);

        // Envoyer email d'annulation
        try {
            Mail::to($rendezVou->patient->user->email)->send(new RendezVousAnnule($rendezVou));
        } catch (\Exception $e) {
            // Log l'erreur sans bloquer
        }

        return response()->json([
            'message' => 'Rendez-vous annulé.',
            'rendez_vous' => $rendezVou,
        ]);
    }

    /**
     * Confirmer l'arrivée du patient (secrétaire)
     */
    public function honorer(RendezVous $rendezVou)
    {
        if (!in_array($rendezVou->statut, ['En attente', 'Confirmé'])) {
            return response()->json(['message' => 'Ce RDV ne peut pas être honoré.'], 422);
        }

        $rendezVou->update(['statut' => 'Honoré']);

        return response()->json([
            'message' => 'Patient arrivé. RDV honoré.',
            'rendez_vous' => $rendezVou,
        ]);
    }
}