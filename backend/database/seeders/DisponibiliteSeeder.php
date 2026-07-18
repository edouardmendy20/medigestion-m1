<?php

namespace Database\Seeders;

use App\Models\Medecin;
use App\Models\Disponibilite;
use Illuminate\Database\Seeder;

class DisponibiliteSeeder extends Seeder
{
    public function run(): void
    {
        $medecins = Medecin::all();

        foreach ($medecins as $medecin) {
            // Du lundi (1) au vendredi (5), de 8h à 16h
            for ($jour = 1; $jour <= 5; $jour++) {
                Disponibilite::create([
                    'medecin_id' => $medecin->id,
                    'jour_semaine' => $jour,
                    'heure_debut' => '08:00:00',
                    'heure_fin' => '16:00:00',
                ]);
            }
        }

        $this->command->info(Disponibilite::count() . ' disponibilités créées pour ' . $medecins->count() . ' médecins.');
    }
}