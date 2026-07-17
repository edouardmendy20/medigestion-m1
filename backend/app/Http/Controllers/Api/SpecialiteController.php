<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Specialite;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class SpecialiteController extends Controller
{
    public function index()
    {
        return response()->json(Specialite::all());
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'libelle' => 'required|string|max:150|unique:specialites,libelle',
            'description' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $specialite = Specialite::create($request->all());

        return response()->json([
            'message' => 'Spécialité créée.',
            'specialite' => $specialite,
        ], 201);
    }

    public function show(Specialite $specialite)
    {
        $specialite->load('medecins.user');
        return response()->json($specialite);
    }

    public function update(Request $request, Specialite $specialite)
    {
        $validator = Validator::make($request->all(), [
            'libelle' => 'required|string|max:150|unique:specialites,libelle,' . $specialite->id,
            'description' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $specialite->update($request->all());

        return response()->json([
            'message' => 'Spécialité mise à jour.',
            'specialite' => $specialite,
        ]);
    }

    public function destroy(Specialite $specialite)
    {
        $specialite->delete();
        return response()->json(['message' => 'Spécialité supprimée.']);
    }
}