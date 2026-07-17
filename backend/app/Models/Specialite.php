<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Specialite extends Model
{
    protected $table = 'specialites';

    protected $fillable = [
        'libelle',
        'description',
    ];

    public function medecins()
    {
        return $this->belongsToMany(Medecin::class, 'medecin_specialite', 'specialite_id', 'medecin_id')
            ->withTimestamps();
    }
}