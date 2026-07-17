<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Blocage;
use App\Models\Disponibilite;
use App\Models\Medecin;
use App\Models\RendezVous;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CreneauController extends Controller
{
    /**
     * ÉTAPE 1 : Récupérer les disponibilités théoriques
     */
    private function getDisponibilitesTheoriques(Medecin $medecin, Carbon $date)
    {
        $jourSemaine = $date->dayOfWeek;

        $dispos = Disponibilite::where('medecin_id', $medecin->id)
            ->where('jour_semaine', $jourSemaine)
            ->get();

        $creneaux = [];
        $dureeConsultation = 30; // minutes

        foreach ($dispos as $dispo) {
            $heureDebut = Carbon::parse($dispo->heure_debut);
            $heureFin = Carbon::parse($dispo->heure_fin);

            while ($heureDebut->copy()->addMinutes($dureeConsultation)->lte($heureFin)) {
                $creneaux[] = [
                    'heure_debut' => $heureDebut->format('H:i'),
                    'heure_fin' => $heureDebut->copy()->addMinutes($dureeConsultation)->format('H:i'),
                ];
                $heureDebut->addMinutes($dureeConsultation);
            }
        }

        return $creneaux;
    }

    /**
     * ÉTAPE 2 : Soustraire les rendez-vous
     */
    private function soustraireRendezVous($creneaux, Medecin $medecin, Carbon $date)
    {
        $rendezVous = RendezVous::where('medecin_id', $medecin->id)
            ->where('date_reservation', $date->format('Y-m-d'))
            ->whereIn('statut', ['En attente', 'Confirmé'])
            ->get();

        $creneauxLibres = [];

        foreach ($creneaux as $creneau) {
            $estLibre = true;

            foreach ($rendezVous as $rdv) {
                if (
                    $creneau['heure_debut'] < $rdv->heure_fin &&
                    $creneau['heure_fin'] > $rdv->heure_debut
                ) {
                    $estLibre = false;
                    break;
                }
            }

            if ($estLibre) {
                $creneauxLibres[] = $creneau;
            }
        }

        return $creneauxLibres;
    }

    /**
     * ÉTAPE 3 : Soustraire les blocages manuels
     */
    private function soustraireBlocages($creneaux, Medecin $medecin, Carbon $date)
    {
        $blocages = Blocage::where('medecin_id', $medecin->id)
            ->where('date_blocage', $date->format('Y-m-d'))
            ->get();

        $creneauxFinaux = [];

        foreach ($creneaux as $creneau) {
            $estLibre = true;

            foreach ($blocages as $blocage) {
                if (
                    $creneau['heure_debut'] < $blocage->heure_fin &&
                    $creneau['heure_fin'] > $blocage->heure_debut
                ) {
                    $estLibre = false;
                    break;
                }
            }

            if ($estLibre) {
                $creneauxFinaux[] = $creneau;
            }
        }

        return $creneauxFinaux;
    }

    /**
     * ENDPOINT : Créneaux libres
     */
    public function getCreneauxLibres(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'medecin_id' => 'required|exists:medecins,id',
            'date' => 'required|date|after_or_equal:today',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $medecin = Medecin::findOrFail($request->medecin_id);
        $date = Carbon::parse($request->date);

        // ÉTAPE 1
        $creneauxTheoriques = $this->getDisponibilitesTheoriques($medecin, $date);

        // ÉTAPE 2
        $creneauxApresRDV = $this->soustraireRendezVous($creneauxTheoriques, $medecin, $date);

        // ÉTAPE 3
        $creneauxFinaux = $this->soustraireBlocages($creneauxApresRDV, $medecin, $date);

        return response()->json([
            'medecin' => $medecin->load('user'),
            'date' => $date->format('Y-m-d'),
            'jour' => $date->locale('fr')->dayName,
            'creneaux_libres' => $creneauxFinaux,
            'total_creneaux' => count($creneauxFinaux),
        ]);
    }
}