<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Patient;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    /**
     * Inscription d'un patient
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nom' => 'required|string|max:100',
            'prenom' => 'required|string|max:100',
            'email' => 'required|string|email|max:180|unique:utilisateurs,email',
            'telephone' => 'nullable|string|max:20|unique:utilisateurs,telephone',
            'mot_de_passe' => ['required', 'confirmed', Password::min(8)->letters()->numbers()],
            'date_naissance' => 'nullable|date',
            'adresse' => 'nullable|string',
            'groupe_sanguin' => 'nullable|string|max:5',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Création de l'utilisateur
        $user = User::create([
            'nom' => $request->nom,
            'prenom' => $request->prenom,
            'email' => $request->email,
            'telephone' => $request->telephone,
            'mot_de_passe' => Hash::make($request->mot_de_passe),
            'role' => 'Patient',
            'statut' => true,
        ]);

        // Création du profil patient
        Patient::create([
            'user_id' => $user->id,
            'date_naissance' => $request->date_naissance,
            'adresse' => $request->adresse,
            'groupe_sanguin' => $request->groupe_sanguin,
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Inscription réussie.',
            'user' => $user->load('patient'),
            'token' => $token,
        ], 201);
    }

    /**
     * Connexion pour tous les utilisateurs
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email',
            'mot_de_passe' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = User::where('email', $request->email)->first();

        // Vérification des identifiants
        if (!$user || !Hash::check($request->mot_de_passe, $user->mot_de_passe)) {
            return response()->json([
                'message' => 'Identifiants incorrects.'
            ], 401);
        }

        // Vérification du statut du compte
        if (!$user->statut) {
            return response()->json([
                'message' => 'Votre compte a été désactivé. Contactez l\'administration.'
            ], 403);
        }

        // Révocation des anciens tokens
        $user->tokens()->delete();

        $token = $user->createToken('auth_token')->plainTextToken;

        // Chargement sécurisé des relations
        if (in_array($user->role, ['Patient', 'Medecin'])) {
            $relation = $user->role === 'Patient' ? 'patient' : 'medecin';
            $user->load($relation);
        }

        return response()->json([
            'message' => 'Connexion réussie.',
            'user' => $user,
            'token' => $token,
        ]);
    }

    /**
     * Récupérer le profil utilisateur connecté
     */
    public function profile(Request $request)
    {
        $user = $request->user();
        
        if (in_array($user->role, ['Patient', 'Medecin'])) {
            $relation = $user->role === 'Patient' ? 'patient' : 'medecin';
            $user->load($relation);
        }

        return response()->json($user);
    }

    /**
     * Déconnexion
     */
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Déconnexion réussie.'
        ]);
    }

    /**
     * Déconnexion de tous les appareils
     */
    public function logoutAll(Request $request)
    {
        $request->user()->tokens()->delete();

        return response()->json([
            'message' => 'Déconnexion de tous les appareils réussie.'
        ]);
    }
}