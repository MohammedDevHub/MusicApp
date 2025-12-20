//
//  PlayerViewController.swift
//  MyMusic
//
//  Created by Ahmed Emad on 12/11/2025.
//

import AVFoundation
import UIKit

class PlayerViewController: UIViewController {

    public var position: Int = 0
    public var songs: [Song] = []

    @IBOutlet var holder: UIView!

    var player: AVAudioPlayer?
    var timer: Timer?

    // User Interface elements

    private let albumImageView: UIImageView = {
        
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    private let songNameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0 // line wrap
        return label
    }()

    private let artistNameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0 // line wrap
        return label
    }()

    private let albumNameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0 // line wrap
        return label
    }()

    let playPauseButton = UIButton()
    let progressView: UIProgressView = {
            let progress = UIProgressView(progressViewStyle: .default)
            progress.progress = 0
            return progress
        }()
    
    // Slider for volume
       let volumeSlider = UISlider()
       // Slider for song progress
       let songSlider = UISlider()
       // Labels for time
       let currentTimeLabel = UILabel()
       let durationLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if holder.subviews.count == 0 {
            configure()
        }
    }

    func configure() {
        timer?.invalidate()
        // set up player
        let song = songs[position]

        guard let path = Bundle.main.path(forResource: song.trackName, ofType: "mp3") else {
                    print("File not found")
                    return
                }

        do {
            try AVAudioSession.sharedInstance().setMode(.default)
            try AVAudioSession.sharedInstance().setActive(true, options: .notifyOthersOnDeactivation)

           

            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
                      player?.volume = 0.5
                      player?.play()
                      startProgressTimer()
        }
        catch {
            print("error occurred")
        }

        // set up user interface elements

        // album cover
        let imageSize = holder.frame.size.width - 20
        albumImageView.frame = CGRect(x: 10, y: 10, width: imageSize, height: imageSize)
        albumImageView.image = UIImage(named: song.imageName)
        holder.addSubview(albumImageView)

        let labelHeight: CGFloat = 30
        songNameLabel.frame = CGRect(x: 10, y: albumImageView.frame.maxY + 10, width: holder.frame.size.width - 20, height: labelHeight)
        albumNameLabel.frame = CGRect(x: 10, y: songNameLabel.frame.maxY, width: holder.frame.size.width - 20, height: labelHeight)
        artistNameLabel.frame = CGRect(x: 10, y: albumNameLabel.frame.maxY, width: holder.frame.size.width - 20, height: labelHeight)

        songNameLabel.text = song.name
        albumNameLabel.text = song.albumName
        artistNameLabel.text = song.artistName

        holder.addSubview(songNameLabel)
        holder.addSubview(albumNameLabel)
        holder.addSubview(artistNameLabel)

        //  Playback Controls
        let nextButton = UIButton()
        let backButton = UIButton()
        let buttonSize: CGFloat = 70
        let yPosition = artistNameLabel.frame.maxY + 20

        playPauseButton.frame = CGRect(x: (holder.frame.size.width - buttonSize)/2, y: yPosition, width: buttonSize, height: buttonSize)
        nextButton.frame = CGRect(x: holder.frame.size.width - buttonSize - 20, y: yPosition, width: buttonSize, height: buttonSize)
        backButton.frame = CGRect(x: 20, y: yPosition, width: buttonSize, height: buttonSize)

        playPauseButton.addTarget(self, action: #selector(didTapPlayPauseButton), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(didTapNextButton), for: .touchUpInside)
        backButton.addTarget(self, action: #selector(didTapBackButton), for: .touchUpInside)

        playPauseButton.setBackgroundImage(UIImage(systemName: "pause.fill"), for: .normal)
        backButton.setBackgroundImage(UIImage(systemName: "backward.fill"), for: .normal)
        nextButton.setBackgroundImage(UIImage(systemName: "forward.fill"), for: .normal)

        playPauseButton.tintColor = .black
        backButton.tintColor = .black
        nextButton.tintColor = .black

        holder.addSubview(playPauseButton)
        holder.addSubview(nextButton)
        holder.addSubview(backButton)

        // Song Progress Slider
        songSlider.frame = CGRect(x: 20, y: playPauseButton.frame.maxY + 25, width: holder.frame.size.width - 40, height: 30)
        songSlider.minimumValue = 0
        songSlider.maximumValue = 1
        songSlider.value = 0
        songSlider.addTarget(self, action: #selector(didSlideSongSlider(_:)), for: .valueChanged)
        holder.addSubview(songSlider)

        // Time labels
        currentTimeLabel.frame = CGRect(x: 20, y: songSlider.frame.maxY, width: 50, height: 20)
        currentTimeLabel.font = UIFont.systemFont(ofSize: 12)
        currentTimeLabel.text = "0:00"
        holder.addSubview(currentTimeLabel)

        durationLabel.frame = CGRect(x: holder.frame.size.width - 70, y: songSlider.frame.maxY, width: 50, height: 20)
        durationLabel.font = UIFont.systemFont(ofSize: 12)
        durationLabel.textAlignment = .right
        durationLabel.text = formatTime(player?.duration ?? 0)
        holder.addSubview(durationLabel)

        //  Volume Slider
        volumeSlider.frame = CGRect(x: 20, y: songSlider.frame.maxY + 30, width: holder.frame.size.width - 40, height: 30)
        volumeSlider.minimumValue = 0
        volumeSlider.maximumValue = 1
        volumeSlider.value = 0.5
        volumeSlider.addTarget(self, action: #selector(didSlideVolumeSlider(_:)), for: .valueChanged)
        holder.addSubview(volumeSlider)
    }
    
    func startProgressTimer() {
            timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                guard let player = self.player else { return }
                let progress = Float(player.currentTime / player.duration)
                self.songSlider.value = progress
                self.progressView.progress = progress
                self.currentTimeLabel.text = self.formatTime(player.currentTime)

                //Play Next Music
            
                if progress >= 1.0 {
                    self.didTapNextButton()
                }
            }
        }

    @objc func didTapBackButton() {
            if position > 0 {
                position -= 1
                player?.stop()
                timer?.invalidate()
                holder.subviews.forEach { $0.removeFromSuperview() }
                configure()
            }
        }
    
    @objc func didTapNextButton() {
          if position < songs.count - 1 {
              position += 1
              player?.stop()
              timer?.invalidate()
              holder.subviews.forEach { $0.removeFromSuperview() }
              configure()
          }
      }

    @objc func didTapPlayPauseButton() {
           guard let player = player else { return }
           if player.isPlaying {
               player.pause()
               playPauseButton.setBackgroundImage(UIImage(systemName: "play.fill"), for: .normal)
           } else {
               player.play()
               playPauseButton.setBackgroundImage(UIImage(systemName: "pause.fill"), for: .normal)
           }
       }

    @objc func didSlideVolumeSlider(_ slider: UISlider) {
          player?.volume = slider.value
      }

      @objc func didSlideSongSlider(_ slider: UISlider) {
          guard let player = player else { return }
          player.currentTime = TimeInterval(slider.value) * player.duration
          currentTimeLabel.text = formatTime(player.currentTime)
      }
    
    func formatTime(_ time: TimeInterval) -> String {
          let minutes = Int(time) / 60
          let seconds = Int(time) % 60
          return String(format: "%d:%02d", minutes, seconds)
      }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
            player?.stop()
            timer?.invalidate()
        }
    }


