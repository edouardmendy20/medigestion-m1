<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #2196F3; color: white; padding: 20px; text-align: center; border-radius: 5px 5px 0 0; }
        .content { background: #f9f9f9; padding: 20px; border: 1px solid #ddd; }
        .details { background: white; padding: 15px; border-radius: 5px; margin: 15px 0; }
        .important { background: #FFF3CD; border: 1px solid #FFC107; padding: 10px; border-radius: 5px; margin: 15px 0; }
        .footer { text-align: center; color: #777; font-size: 12px; margin-top: 20px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>⏰ Rappel de Rendez-vous</h1>
        </div>
        <div class="content">
            <p>Bonjour {{ $rendezVous->patient->user->prenom }} {{ $rendezVous->patient->user->nom }},</p>
            <p>Ceci est un rappel concernant votre rendez-vous de <strong>demain</strong> :</p>
            
            <div class="details">
                <p><strong>📅 Date :</strong> {{ \Carbon\Carbon::parse($rendezVous->date_reservation)->format('d/m/Y') }}</p>
                <p><strong>🕐 Heure :</strong> {{ $rendezVous->heure_debut }} - {{ $rendezVous->heure_fin }}</p>
                <p><strong>👨‍⚕️ Médecin :</strong> Dr {{ $rendezVous->medecin->user->prenom }} {{ $rendezVous->medecin->user->nom }}</p>
                <p><strong>🏥 Cabinet :</strong> {{ $rendezVous->medecin->cabinet }}</p>
                <p><strong>📋 Motif :</strong> {{ $rendezVous->motif ?? 'Non spécifié' }}</p>
            </div>
            
            <div class="important">
                <p><strong>⚠️ Important :</strong></p>
                <ul>
                    <li>Veuillez vous présenter <strong>15 minutes avant</strong> l'heure du rendez-vous.</li>
                    <li>Apportez vos documents médicaux et votre pièce d'identité.</li>
                    <li>En cas d'empêchement, merci d'annuler votre rendez-vous au plus tôt.</li>
                </ul>
            </div>
            
            <p>Nous vous souhaitons une bonne journée.</p>
        </div>
        <div class="footer">
            <p>MediGestion - Système de Gestion Hospitalière</p>
            <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
        </div>
    </div>
</body>
</html>