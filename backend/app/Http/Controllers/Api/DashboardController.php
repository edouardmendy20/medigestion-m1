<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Medecin;
use App\Models\Patient;
use App\Models\RendezVous;
use App\Models\Specialite;
use Carbon\Carbon;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index()
    {
        $today = Carbon::today();

        // Total RDV
        $totalRdv = RendezVous::count();

        // RDV du jour
        $rdvDuJour = RendezVous::whereDate('date_reservation', $today)->count();

        // RDV par statut
        $rdvConfirmes = RendezVous::where('statut', 'Confirmé')->count();
        $rdvHonores = RendezVous::where('statut', 'Honoré')->count();
        $rdvAnnules = RendezVous::where('statut', 'Annulé')->count();
        $rdvEnAttente = RendezVous::where('statut', 'En attente')->count();

        // Taux d'annulation
        $tauxAnnulation = $totalRdv > 0 ? round(($rdvAnnules / $totalRdv) * 100, 2) : 0;

        // Taux d'honorés
        $tauxHonores = $totalRdv > 0 ? round(($rdvHonores / $totalRdv) * 100, 2) : 0;

        // RDV par mois (6 derniers mois)
        $rdvParMois = [];
        for ($i = 5; $i >= 0; $i--) {
            $date = Carbon::now()->subMonths($i);
            $mois = $date->format('Y-m');
            $nomMois = $date->locale('fr')->monthName;
            $count = RendezVous::whereYear('date_reservation', $date->year)
                ->whereMonth('date_reservation', $date->month)
                ->count();
            $rdvParMois[] = [
                'mois' => $mois,
                'nom' => $nomMois,
                'total' => $count,
            ];
        }

        // Top 5 médecins
        $topMedecins = Medecin::with('user')
            ->withCount('rendezVous')
            ->orderByDesc('rendez_vous_count')
            ->limit(5)
            ->get()
            ->map(function ($m) {
                return [
                    'id' => $m->id,
                    'nom' => $m->user->prenom . ' ' . $m->user->nom,
                    'total_rdv' => $m->rendez_vous_count,
                ];
            });

        // Total patients
        $totalPatients = Patient::count();

        // Total médecins
        $totalMedecins = Medecin::count();

        // Total spécialités
        $totalSpecialites = Specialite::count();

        return response()->json([
            'total_rdv' => $totalRdv,
            'rdv_du_jour' => $rdvDuJour,
            'rdv_confirmes' => $rdvConfirmes,
            'rdv_honores' => $rdvHonores,
            'rdv_annules' => $rdvAnnules,
            'rdv_en_attente' => $rdvEnAttente,
            'taux_annulation' => $tauxAnnulation,
            'taux_honores' => $tauxHonores,
            'rdv_par_mois' => $rdvParMois,
            'total_patients' => $totalPatients,
            'total_medecins' => $totalMedecins,
            'total_specialites' => $totalSpecialites,
            'top_medecins' => $topMedecins,
        ]);
    }
}