<?php

namespace App\Console\Commands;

use App\Mail\RappelRendezVous;
use App\Models\RendezVous;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

class EnvoyerRappelsRendezVous extends Command
{
    protected $signature = 'rdv:envoyer-rappels';
    protected $description = 'Envoie les rappels de RDV 24h avant';

    public function handle()
    {
        $demain = now()->addDay()->format('Y-m-d');

        $rdvs = RendezVous::with(['patient.user', 'medecin.user'])
            ->where('date_reservation', $demain)
            ->whereIn('statut', ['En attente', 'Confirmé'])
            ->get();

        $count = 0;
        foreach ($rdvs as $rdv) {
            try {
                Mail::to($rdv->patient->user->email)->send(new RappelRendezVous($rdv));
                $count++;
            } catch (\Exception $e) {
                $this->error("Erreur pour RDV #{$rdv->id}: " . $e->getMessage());
            }
        }

        $this->info("$count rappels envoyés pour le $demain.");
        return 0;
    }
}