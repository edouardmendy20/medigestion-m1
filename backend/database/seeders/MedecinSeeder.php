<?php

namespace Database\Seeders;

use App\Models\Medecin;
use App\Models\Specialite;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class MedecinSeeder extends Seeder
{
    public function run(): void
    {
        // Créer les spécialités d'abord
        $specialites = [
            ['libelle' => 'Cardiologie', 'description' => 'Spécialité du cœur et des vaisseaux'],
            ['libelle' => 'Dermatologie', 'description' => 'Spécialité de la peau'],
            ['libelle' => 'Pédiatrie', 'description' => 'Médecine des enfants'],
            ['libelle' => 'Ophtalmologie', 'description' => 'Spécialité des yeux'],
            ['libelle' => 'ORL', 'description' => 'Oto-rhino-laryngologie'],
            ['libelle' => 'Neurologie', 'description' => 'Spécialité du système nerveux'],
            ['libelle' => 'Gynécologie', 'description' => 'Santé de la femme'],
            ['libelle' => 'Radiologie', 'description' => 'Imagerie médicale'],
            ['libelle' => 'Chirurgie', 'description' => 'Chirurgie générale'],
            ['libelle' => 'Psychiatrie', 'description' => 'Santé mentale'],
        ];

        foreach ($specialites as $spec) {
            Specialite::firstOrCreate(['libelle' => $spec['libelle']], $spec);
        }

        $allSpecialites = Specialite::all();

        // Liste de 12 médecins
        $medecins = [
            ['nom' => 'Ndiaye', 'prenom' => 'Ibrahima', 'email' => 'ibrahima.ndiaye@medigestion.sn', 'telephone' => '771000001', 'cabinet' => 'Cabinet A, 2e étage, Bureau 201', 'biographie' => 'Cardiologue expérimenté, 15 ans de pratique.'],
            ['nom' => 'Sow', 'prenom' => 'Fatoumata', 'email' => 'fatoumata.sow@medigestion.sn', 'telephone' => '771000002', 'cabinet' => 'Cabinet A, 1er étage, Bureau 102', 'biographie' => 'Dermatologue reconnue, spécialiste des pathologies cutanées.'],
            ['nom' => 'Diallo', 'prenom' => 'Mamadou', 'email' => 'mamadou.diallo@medigestion.sn', 'telephone' => '771000003', 'cabinet' => 'Cabinet B, 3e étage, Bureau 301', 'biographie' => 'Pédiatre passionné, 10 ans au service des enfants.'],
            ['nom' => 'Ba', 'prenom' => 'Aissatou', 'email' => 'aissatou.ba@medigestion.sn', 'telephone' => '771000004', 'cabinet' => 'Cabinet B, 2e étage, Bureau 205', 'biographie' => 'Ophtalmologue diplômée de Dakar, experte en chirurgie réfractive.'],
            ['nom' => 'Gueye', 'prenom' => 'Serigne', 'email' => 'serigne.gueye@medigestion.sn', 'telephone' => '771000005', 'cabinet' => 'Cabinet A, 4e étage, Bureau 401', 'biographie' => 'ORL compétent, spécialiste des troubles auditifs.'],
            ['nom' => 'Faye', 'prenom' => 'Marieme', 'email' => 'marieme.faye@medigestion.sn', 'telephone' => '771000006', 'cabinet' => 'Cabinet C, 1er étage, Bureau 101', 'biographie' => 'Neurologue de renom, 20 ans d\'expérience.'],
            ['nom' => 'Diop', 'prenom' => 'Ousmane', 'email' => 'ousmane.diop@medigestion.sn', 'telephone' => '771000007', 'cabinet' => 'Cabinet C, 2e étage, Bureau 202', 'biographie' => 'Gynécologue-obstétricien dévoué à la santé des femmes.'],
            ['nom' => 'Camara', 'prenom' => 'Khadija', 'email' => 'khadija.camara@medigestion.sn', 'telephone' => '771000008', 'cabinet' => 'Cabinet A, 3e étage, Bureau 303', 'biographie' => 'Radiologue experte en imagerie par résonance magnétique.'],
            ['nom' => 'Seck', 'prenom' => 'Abdoulaye', 'email' => 'abdoulaye.seck@medigestion.sn', 'telephone' => '771000009', 'cabinet' => 'Cabinet B, 5e étage, Bloc opératoire', 'biographie' => 'Chirurgien général, spécialisé en laparoscopie.'],
            ['nom' => 'Tall', 'prenom' => 'Rokhaya', 'email' => 'rokhaya.tall@medigestion.sn', 'telephone' => '771000010', 'cabinet' => 'Cabinet C, 3e étage, Bureau 304', 'biographie' => 'Psychiatre à l\'écoute, formée aux thérapies cognitivo-comportementales.'],
            ['nom' => 'Mbengue', 'prenom' => 'Cheikh', 'email' => 'cheikh.mbengue@medigestion.sn', 'telephone' => '771000011', 'cabinet' => 'Cabinet A, 5e étage, Bureau 502', 'biographie' => 'Cardiologue interventionnel, formé à Paris.'],
            ['nom' => 'Sarr', 'prenom' => 'Aminata', 'email' => 'aminata.sarr@medigestion.sn', 'telephone' => '771000012', 'cabinet' => 'Cabinet B, 1er étage, Bureau 104', 'biographie' => 'Pédiatre et néonatologue, 8 ans d\'expérience.'],
        ];

        foreach ($medecins as $index => $med) {
            $user = User::firstOrCreate(
                ['email' => $med['email']],
                [
                    'nom' => $med['nom'],
                    'prenom' => $med['prenom'],
                    'telephone' => $med['telephone'],
                    'mot_de_passe' => Hash::make('Medecin123'),
                    'role' => 'Medecin',
                    'statut' => true,
                ]
            );

            $medecin = Medecin::firstOrCreate(
                ['user_id' => $user->id],
                [
                    'cabinet' => $med['cabinet'],
                    'biographie' => $med['biographie'],
                ]
            );

            // Associer 1 à 3 spécialités aléatoires
            $nbSpecialites = rand(1, 3);
            $specialitesIds = $allSpecialites->random($nbSpecialites)->pluck('id')->toArray();
            $medecin->specialites()->syncWithoutDetaching($specialitesIds);
        }

        echo "12 médecins créés avec succès !\n";
    }
}