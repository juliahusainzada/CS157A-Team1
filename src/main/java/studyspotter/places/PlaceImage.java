package studyspotter.places;

public class PlaceImage {
    private final int imageId;
    private final int placeId;
    private final String filename;
    private final String caption;
    private final int displayOrder;

    public PlaceImage(
            int imageId,
            int placeId,
            String filename,
            String caption,
            int displayOrder) {
        this.imageId = imageId;
        this.placeId = placeId;
        this.filename = filename;
        this.caption = caption;
        this.displayOrder = displayOrder;
    }

    public int getImageId() {
        return imageId;
    }

    public int getPlaceId() {
        return placeId;
    }

    public String getFilename() {
        return filename;
    }

    public String getCaption() {
        return caption;
    }

    public int getDisplayOrder() {
        return displayOrder;
    }
}
