<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Blocage extends Model
{
    protected $table = 'blocages';

    protected $fillable = [
        'medecin_id',
        'date_blocage',
        'heure_debut',
        'heure_fin',
        'motif',
    ];

    public function medecin(): BelongsTo
    {
        return $this->belongsTo(Medecin::class, 'medecin_id');
    }
}