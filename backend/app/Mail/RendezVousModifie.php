<?php

namespace App\Mail;

use App\Models\RendezVous;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class RendezVousModifie extends Mailable
{
    use Queueable, SerializesModels;

    public $rendezVous;

    public function __construct(RendezVous $rendezVous)
    {
        $this->rendezVous = $rendezVous->load(['patient.user', 'medecin.user']);
    }

    public function build()
    {
        return $this->subject('Modification de votre rendez-vous - MediGestion')
                    ->view('emails.rendez-vous.modifie');
    }
}