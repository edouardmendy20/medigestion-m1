<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\SpecialiteController;
use App\Http\Controllers\Api\MedecinController;
use App\Http\Controllers\Api\DisponibiliteController;
use App\Http\Controllers\Api\CreneauController;
use App\Http\Controllers\Api\RendezVousController;
use App\Http\Controllers\Api\DashboardController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Routes publiques (sans authentification)
|--------------------------------------------------------------------------
*/
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::get('/specialites', [SpecialiteController::class, 'index']);
Route::get('/specialites/{specialite}', [SpecialiteController::class, 'show']);

Route::get('/medecins', [MedecinController::class, 'index']);
Route::get('/medecins/{medecin}', [MedecinController::class, 'show']);

Route::get('/creneaux-libres', [CreneauController::class, 'getCreneauxLibres']);

/*
|--------------------------------------------------------------------------
| Routes protégées (authentification requise)
|--------------------------------------------------------------------------
*/
Route::middleware('auth:sanctum')->group(function () {

    // Profil et déconnexion
    Route::get('/profile', [AuthController::class, 'profile']);
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::post('/logout-all', [AuthController::class, 'logoutAll']);

    // Routes Rendez-vous (Accessibles aux rôles authentifiés)
    Route::get('/rendez-vous', [RendezVousController::class, 'index']);
    Route::get('/rendez-vous/{rendezVou}', [RendezVousController::class, 'show']);
    Route::post('/rendez-vous', [RendezVousController::class, 'store']);
    Route::put('/rendez-vous/{rendezVou}', [RendezVousController::class, 'update']);
    Route::delete('/rendez-vous/{rendezVou}', [RendezVousController::class, 'destroy']);
    
    // Honorer un RDV (Admin/Secrétaire uniquement)
    Route::middleware('role:Admin,Secretaire')->put('/rendez-vous/{rendezVou}/honorer', [RendezVousController::class, 'honorer']);

    // Admin
    Route::middleware('role:Admin')->prefix('admin')->group(function () {
        Route::get('/dashboard', [DashboardController::class, 'index']);
        
        Route::apiResource('specialites', SpecialiteController::class)->except(['index', 'show']);
        Route::apiResource('medecins', MedecinController::class)->except(['index', 'show']);
        
        // Nouvelle route pour activer/désactiver le statut d'un médecin
        Route::patch('/medecins/{medecin}/toggle-statut', [MedecinController::class, 'toggleStatut']);
    });

    // Admin, Secrétaire, Médecin
    Route::middleware('role:Admin,Secretaire,Medecin')->group(function () {
        Route::get('/disponibilites', [DisponibiliteController::class, 'index']);
        Route::post('/disponibilites', [DisponibiliteController::class, 'store']);
        Route::delete('/disponibilites/{disponibilite}', [DisponibiliteController::class, 'destroy']);
    });

    // Secrétaire
    Route::middleware('role:Admin,Secretaire')->prefix('secretaire')->group(function () {
        Route::get('/dashboard', function () {
            return response()->json(['message' => 'Bienvenue Secrétaire']);
        });
    });

    // Médecin
    Route::middleware('role:Medecin')->prefix('medecin')->group(function () {
        Route::get('/dashboard', function () {
            return response()->json(['message' => 'Bienvenue Médecin']);
        });
    });

    // Patient
    Route::middleware('role:Patient')->prefix('patient')->group(function () {
        Route::get('/dashboard', function () {
            return response()->json(['message' => 'Bienvenue Patient']);
        });
    });
});