<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class SecretaireSeeder extends Seeder
{
    public function run(): void
    {
        User::firstOrCreate(
            ['email' => 'secretaire@medigestion.sn'],
            [
                'nom' => 'Diouf',
                'prenom' => 'Mame',
                'telephone' => '772000000',
                'mot_de_passe' => Hash::make('Secretaire123'),
                'role' => 'Secretaire',
                'statut' => true,
            ]
        );

        echo "Secrétaire créé : secretaire@medigestion.sn / Secretaire123\n";
    }
}