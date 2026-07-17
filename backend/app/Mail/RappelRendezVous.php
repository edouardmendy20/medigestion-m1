<?php

namespace App\Mail;

use App\Models\RendezVous;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class RappelRendezVous extends Mailable
{
    use Queueable, SerializesModels;

    public $rendezVous;

    public function __construct(RendezVous $rendezVous)
    {
        $this->rendezVous = $rendezVous->load(['patient.user', 'medecin.user']);
    }

    public function build()
    {
        return $this->subject('Rappel : Rendez-vous demain - MediGestion')
                    ->view('emails.rendez-vous.rappel');
    }
}