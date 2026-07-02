import wave
import math
import struct
import os

def generate_tone_with_harmonics(filename, base_freq, duration=0.1, volume=0.4, harmonics=None):
    """Generate a more musical tone with harmonics for richer sound"""
    sample_rate = 44100
    n_samples = int(sample_rate * duration)
    
    if harmonics is None:
        harmonics = [(1.0, 1.0)]  # Just fundamental
    
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        
        for i in range(n_samples):
            t = i / sample_rate
            value = 0
            
            # Add harmonics
            for harmonic_mult, harmonic_amp in harmonics:
                freq = base_freq * harmonic_mult
                value += harmonic_amp * math.sin(2.0 * math.pi * freq * t)
            
            # Normalize and scale
            value = value / len(harmonics)
            value = int(volume * 32767.0 * value)
            
            # ADSR envelope: soft attack, sustain, gentle release
            attack_samples = int(sample_rate * 0.01)  # 10ms attack
            release_samples = int(sample_rate * 0.05)  # 50ms release
            
            if i < attack_samples:
                value = int(value * (i / attack_samples))
            elif i > n_samples - release_samples:
                value = int(value * ((n_samples - i) / release_samples))
                
            data = struct.pack('<h', value)
            wav_file.writeframesraw(data)

def generate_tone_sequence(filename, notes, duration_per_note=0.15, volume=0.4):
    """Generate a melodic sequence"""
    sample_rate = 44100
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        
        for freq in notes:
            n_samples = int(sample_rate * duration_per_note)
            for i in range(n_samples):
                t = i / sample_rate
                
                # Add second harmonic for richness
                value = math.sin(2.0 * math.pi * freq * t)
                value += 0.3 * math.sin(2.0 * math.pi * freq * 2 * t)  # Second harmonic
                value = value / 1.3
                
                value = int(volume * 32767.0 * value)
                
                # Envelope
                attack = int(sample_rate * 0.01)
                release = int(sample_rate * 0.08)
                if i < attack:
                    value = int(value * (i / attack))
                if i > n_samples - release:
                    value = int(value * ((n_samples - i) / release))
                    
                data = struct.pack('<h', value)
                wav_file.writeframesraw(data)

def generate_sounds():
    os.makedirs('assets/sounds', exist_ok=True)
    
    # Click - very soft, high marimba-like tone with harmonics
    generate_tone_with_harmonics(
        'assets/sounds/click.wav',
        base_freq=1200,
        duration=0.04,
        volume=0.25,
        harmonics=[(1.0, 1.0), (2.0, 0.3), (3.0, 0.1)]
    )
    
    # Tile Select - Warm wooden "tok" sound (lower, rounder)
    generate_tone_with_harmonics(
        'assets/sounds/select.wav',
        base_freq=350,
        duration=0.08,
        volume=0.35,
        harmonics=[(1.0, 1.0), (1.5, 0.2)]  # Slightly detuned for warmth
    )
    
    # Match - Pleasant bell-like C5 with rich harmonics
    generate_tone_with_harmonics(
        'assets/sounds/match.wav',
        base_freq=523,
        duration=0.2,
        volume=0.4,
        harmonics=[(1.0, 1.0), (2.0, 0.4), (3.0, 0.2), (4.0, 0.1)]
    )
    
    # Invalid - Gentle low "bonk"
    generate_tone_with_harmonics(
        'assets/sounds/invalid.wav',
        base_freq=180,
        duration=0.15,
        volume=0.3,
        harmonics=[(1.0, 1.0), (1.2, 0.3)]
    )
    
    # Win - Uplifting C Major arpeggio (C E G C)
    generate_tone_sequence(
        'assets/sounds/win.wav',
        [523, 659, 783, 1046],
        duration_per_note=0.18,
        volume=0.45
    )
    
    # Lose - Gentle descending sequence (softer, less harsh)
    generate_tone_sequence(
        'assets/sounds/lose.wav',
        [440, 392, 349],
        duration_per_note=0.25,
        volume=0.35
    )
    
    # Powerup - Ascending sparkly tones
    generate_tone_sequence(
        'assets/sounds/powerup.wav',
        [523, 659, 783],
        duration_per_note=0.12,
        volume=0.4
    )
    
    # Coins - Pleasant chime
    generate_tone_with_harmonics(
        'assets/sounds/coin.wav',
        base_freq=1047,  # C6
        duration=0.15,
        volume=0.35,
        harmonics=[(1.0, 1.0), (2.0, 0.5), (3.0, 0.25)]
    )
    
    print("✨ Relaxing sound effects generated successfully!")

if __name__ == '__main__':
    generate_sounds()
