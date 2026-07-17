<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Medecin;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class MedecinController extends Controller
{
    public function index()
    {
        $medecins = Medecin::with(['user', 'specialites'])->get();
        return response()->json($medecins);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nom' => 'required|string|max:100',
            'prenom' => 'required|string|max:100',
            'email' => 'required|string|email|max:180|unique:utilisateurs,email',
            'telephone' => 'nullable|string|max:20|unique:utilisateurs,telephone',
            'mot_de_passe' => 'required|string|min:8',
            'cabinet' => 'nullable|string|max:255',
            'biographie' => 'nullable|string',
            'specialites' => 'nullable|array',
            'specialites.*' => 'exists:specialites,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = User::create([
            'nom' => $request->nom,
            'prenom' => $request->prenom,
            'email' => $request->email,
            'telephone' => $request->telephone,
            'mot_de_passe' => Hash::make($request->mot_de_passe),
            'role' => 'Medecin',
            'statut' => true,
        ]);

        $medecin = Medecin::create([
            'user_id' => $user->id,
            'cabinet' => $request->cabinet,
            'biographie' => $request->biographie,
        ]);

        if ($request->has('specialites')) {
            $medecin->specialites()->attach($request->specialites);
        }

        $medecin->load(['user', 'specialites']);

        return response()->json([
            'message' => 'Médecin créé.',
            'medecin' => $medecin,
        ], 201);
    }

    public function show(Medecin $medecin)
    {
        $medecin->load(['user', 'specialites', 'disponibilites']);
        return response()->json($medecin);
    }

    public function update(Request $request, Medecin $medecin)
    {
        $validator = Validator::make($request->all(), [
            'nom' => 'sometimes|string|max:100',
            'prenom' => 'sometimes|string|max:100',
            'email' => 'sometimes|string|email|max:180|unique:utilisateurs,email,' . $medecin->user->id,
            'telephone' => 'nullable|string|max:20|unique:utilisateurs,telephone,' . $medecin->user->id,
            'cabinet' => 'nullable|string|max:255',
            'biographie' => 'nullable|string',
            'specialites' => 'nullable|array',
            'specialites.*' => 'exists:specialites,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $medecin->user->update($request->only(['nom', 'prenom', 'email', 'telephone']));
        $medecin->update($request->only(['cabinet', 'biographie']));

        if ($request->has('specialites')) {
            $medecin->specialites()->sync($request->specialites);
        }

        $medecin->load(['user', 'specialites']);

        return response()->json([
            'message' => 'Médecin mis à jour.',
            'medecin' => $medecin,
        ]);
    }

    public function destroy(Medecin $medecin)
    {
        $medecin->user->update(['statut' => false]);
        return response()->json(['message' => 'Médecin désactivé.']);
    }

    public function toggleStatut(Medecin $medecin)
    {
        $nouveauStatut = !$medecin->user->statut;
        $medecin->user->update(['statut' => $nouveauStatut]);

        return response()->json([
            'message' => $nouveauStatut ? 'Compte activé.' : 'Compte désactivé.',
            'medecin' => $medecin->load(['user', 'specialites']),
        ]);
    }
}