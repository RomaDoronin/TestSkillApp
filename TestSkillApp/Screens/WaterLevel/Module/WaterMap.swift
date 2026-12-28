import MapKit
import SwiftUI
import os

struct WaterMap: UIViewRepresentable {
    let model: WaterLevel.MapModel

    func makeCoordinator() -> Coordinator { Coordinator(model: model) }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.isPitchEnabled = false
        map.isRotateEnabled = false
        map.addOverlay(context.coordinator.renderer.overlay, level: .aboveRoads)
        map.addOverlay(MKCircle(center: model.center, radius: model.radius), level: .aboveRoads)
        let pin = MKPointAnnotation()
        pin.coordinate = model.center
        pin.title = "Ваше местоположение"
        map.addAnnotation(pin)
        let padding = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        map.setVisibleMapRect(model.bounds, edgePadding: padding, animated: false)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.renderer.update(model.water)
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        let renderer: WaterRenderer

        init(model: WaterLevel.MapModel) {
            renderer = WaterRenderer(model: model)
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if overlay === renderer.overlay { return renderer }
            let outline = MKCircleRenderer(overlay: overlay)
            outline.strokeColor = .systemBlue
            outline.lineWidth = 1.5
            outline.lineDashPattern = [5, 4]
            return outline
        }
    }
}

nonisolated final class WaterRenderer: MKOverlayRenderer {
    private let image: OSAllocatedUnfairLock<CGImage>
    private let bounds: MKMapRect

    init(model: WaterLevel.MapModel) {
        bounds = model.bounds
        image = OSAllocatedUnfairLock(initialState: model.water)
        let circle = MKCircle(mapRect: model.bounds)
        super.init(overlay: circle)
    }

    func update(_ next: CGImage) {
        let changed = image.withLock { current in
            guard current !== next else { return false }
            current = next
            return true
        }
        if changed { setNeedsDisplay() }
    }

    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        let raster = image.withLock { $0 }
        let target = rect(for: bounds)
        context.saveGState()
        context.translateBy(x: target.minX, y: target.maxY)
        context.scaleBy(x: 1, y: -1)
        context.setAlpha(0.58)
        context.draw(raster, in: CGRect(origin: .zero, size: target.size))
        context.restoreGState()
    }
}
