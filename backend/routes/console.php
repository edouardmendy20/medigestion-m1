<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

// Commande existante
Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Nouvelle commande pour les rappels de rendez-vous
Schedule::command('rdv:envoyer-rappels')->dailyAt('08:00');