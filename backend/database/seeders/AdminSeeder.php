<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        User::create([
            'nom' => 'Admin',
            'prenom' => 'Super',
            'email' => 'admin@medigestion.sn',
            'telephone' => '770000000',
            'mot_de_passe' => Hash::make('Admin1234'),
            'role' => 'Admin',
            'statut' => true,
        ]);

        echo "Admin créé : admin@medigestion.sn / Admin1234\n";
    }
}