<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Medecin extends Model
{
    protected $table = 'medecins';

    protected $fillable = [
        'user_id',
        'cabinet',
        'biographie',
        'photo',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function specialites()
    {
        return $this->belongsToMany(Specialite::class, 'medecin_specialites', 'medecin_id', 'specialite_id');
    }

    public function disponibilites()
    {
        return $this->hasMany(Disponibilite::class, 'medecin_id');
    }

    public function rendezVous()
    {
        return $this->hasMany(RendezVous::class, 'medecin_id');
    }
}