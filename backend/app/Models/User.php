<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    protected $table = 'utilisateurs'; // On utilise la table "utilisateurs"

    protected $fillable = [
        'nom',
        'prenom',
        'email',
        'telephone',
        'mot_de_passe',
        'role',
        'statut',
        'email_verifie',
    ];

    protected $hidden = [
        'mot_de_passe',
        'remember_token',
    ];

    protected $casts = [
        'email_verifie' => 'datetime',
        'statut' => 'boolean',
    ];

    // Relations
    public function patient()
    {
        return $this->hasOne(Patient::class, 'user_id');
    }

    public function medecin()
    {
        return $this->hasOne(Medecin::class, 'user_id');
    }

    // Vérification du rôle
    public function hasRole(string $role): bool
    {
        return $this->role === $role;
    }

    public function isAdmin(): bool
    {
        return $this->role === 'Admin';
    }

    public function isMedecin(): bool
    {
        return $this->role === 'Medecin';
    }

    public function isSecretaire(): bool
    {
        return $this->role === 'Secretaire';
    }

    public function isPatient(): bool
    {
        return $this->role === 'Patient';
    }
    public function getAuthPassword()
{
    return $this->mot_de_passe;
}
}