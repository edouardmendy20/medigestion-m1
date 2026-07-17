<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Disponibilite;
use App\Models\Medecin;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class DisponibiliteController extends Controller
{
    public function index(Request $request)
    {
        $request->validate(['medecin_id' => 'required|exists:medecins,id']);

        $disponibilites = Disponibilite::where('medecin_id', $request->medecin_id)
            ->orderBy('jour_semaine')
            ->orderBy('heure_debut')
            ->get();

        return response()->json($disponibilites);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'medecin_id' => 'required|exists:medecins,id',
            'disponibilites' => 'required|array',
            'disponibilites.*.jour_semaine' => 'required|integer|between:0,6',
            'disponibilites.*.heure_debut' => 'required|date_format:H:i',
            'disponibilites.*.heure_fin' => 'required|date_format:H:i|after:disponibilites.*.heure_debut',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $medecin = Medecin::findOrFail($request->medecin_id);
        $user = $request->user();

        // Vérification : seul le médecin lui-même, admin ou secrétaire
        if ($user->role === 'Medecin' && $medecin->user_id !== $user->id) {
            return response()->json(['message' => 'Non autorisé.'], 403);
        }

        // Supprimer anciennes dispos + créer nouvelles
        $medecin->disponibilites()->delete();

        foreach ($request->disponibilites as $disp) {
            Disponibilite::create([
                'medecin_id' => $medecin->id,
                'jour_semaine' => $disp['jour_semaine'],
                'heure_debut' => $disp['heure_debut'],
                'heure_fin' => $disp['heure_fin'],
            ]);
        }

        return response()->json([
            'message' => 'Disponibilités mises à jour.',
            'disponibilites' => $medecin->disponibilites()->get(),
        ]);
    }

    public function destroy(Disponibilite $disponibilite)
    {
        $disponibilite->delete();
        return response()->json(['message' => 'Disponibilité supprimée.']);
    }
}