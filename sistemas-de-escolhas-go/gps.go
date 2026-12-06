package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"time"
)

// ============================================
// 1. DOMAIN
// ============================================

type Coordinate struct {
	Latitude  float64 `json:"latitude"`
	Longitude float64 `json:"longitude"`
}

type Location struct {
	Name        string     `json:"name"`
	Country     string     `json:"country"`
	Coordinate  Coordinate `json:"coordinate"`
}

type Route struct {
	Origin      Location   `json:"origin"`
	Destination Location   `json:"destination"`
	Waypoints   []Location `json:"waypoints"`
	DistanceKM  float64    `json:"distance_km"`
	DurationMin float64    `json:"duration_minutes"`
}

type TravelMode string

const (
	Walking TravelMode = "walking"
	Cycling TravelMode = "cycling"
	Driving TravelMode = "driving"
)

type NavigationResult struct {
	Route       Route      `json:"route"`
	TravelMode  TravelMode `json:"travel_mode"`
	Instructions []string  `json:"instructions"`
}

// ============================================
// 2. VALIDATION
// ============================================

func ValidateCoordinate(c Coordinate) error {
	if math.IsNaN(c.Latitude) || math.IsInf(c.Latitude, 0) ||
		math.IsNaN(c.Longitude) || math.IsInf(c.Longitude, 0) {
		return errors.New("coordenadas inválidas")
	}

	if c.Latitude < -90 || c.Latitude > 90 {
		return errors.New("latitude fora dos limites")
	}

	if c.Longitude < -180 || c.Longitude > 180 {
		return errors.New("longitude fora dos limites")
	}

	return nil
}

func ValidateTravelMode(mode TravelMode) error {
	if mode != Walking && mode != Cycling && mode != Driving {
		return errors.New("modalidade de transporte inválida")
	}

	return nil
}

// ============================================
// 3. GEOGRAPHIC CALCULATIONS
// ============================================

func ToRadians(degrees float64) float64 {
	return degrees * math.Pi / 180
}

func CalculateDistance(a, b Coordinate) (float64, error) {
	if err := ValidateCoordinate(a); err != nil {
		return 0, err
	}

	if err := ValidateCoordinate(b); err != nil {
		return 0, err
	}

	const earthRadius = 6371.0

	lat1 := ToRadians(a.Latitude)
	lat2 := ToRadians(b.Latitude)

	deltaLat := ToRadians(b.Latitude - a.Latitude)
	deltaLon := ToRadians(b.Longitude - a.Longitude)

	h := math.Pow(math.Sin(deltaLat/2), 2) +
		math.Cos(lat1)*math.Cos(lat2)*
			math.Pow(math.Sin(deltaLon/2), 2)

	distance := 2 * earthRadius *
		math.Atan2(math.Sqrt(h), math.Sqrt(1-h))

	return distance, nil
}

// ============================================
// 4. DISTANCE CONVERSION
// ============================================

func KilometersToMiles(km float64) float64 {
	return km * 0.621371
}

func MilesToKilometers(miles float64) float64 {
	return miles / 0.621371
}

func KilometersToMeters(km float64) float64 {
	return km * 1000
}

// ============================================
// 5. TRAVEL ESTIMATION
// ============================================

func AverageSpeed(mode TravelMode) (float64, error) {
	switch mode {
	case Walking:
		return 5, nil
	case Cycling:
		return 18, nil
	case Driving:
		return 60, nil
	default:
		return 0, errors.New("modalidade inválida")
	}
}

func EstimateTravelTime(
	distance float64,
	mode TravelMode,
) (float64, error) {
	if distance < 0 || math.IsNaN(distance) ||
		math.IsInf(distance, 0) {
		return 0, errors.New("distância inválida")
	}

	speed, err := AverageSpeed(mode)

	if err != nil {
		return 0, err
	}

	return distance / speed * 60, nil
}

// ============================================
// 6. GEOGRAPHIC ROUTING
// ============================================

func CalculateRoute(
	origin Location,
	destination Location,
	waypoints []Location,
) (Route, error) {

	if err := ValidateCoordinate(origin.Coordinate); err != nil {
		return Route{}, err
	}

	if err := ValidateCoordinate(destination.Coordinate); err != nil {
		return Route{}, err
	}

	return calculateSegments(
		origin,
		destination,
		waypoints,
		0,
		0,
	)
}

func calculateSegments(
	origin Location,
	destination Location,
	waypoints []Location,
	index int,
	totalDistance float64,
) (Route, error) {

	if index > len(waypoints) {
		return Route{
			Origin:      origin,
			Destination: destination,
			Waypoints:   waypoints,
			DistanceKM:  totalDistance,
		}, nil
	}

	current := origin
	next := destination

	if index < len(waypoints) {
		next = waypoints[index]
	}

	distance, err := CalculateDistance(
		current.Coordinate,
		next.Coordinate,
	)

	if err != nil {
		return Route{}, err
	}

	if index < len(waypoints) {
		return calculateSegments(
			waypoints[index],
			destination,
			waypoints,
			index+1,
			totalDistance+distance,
		)
	}

	return Route{
		Origin:      origin,
		Destination: destination,
		Waypoints:   waypoints,
		DistanceKM:  totalDistance + distance,
	}, nil
}

// ============================================
// 7. NAVIGATION
// ============================================

func GenerateInstructions(
	route Route,
	mode TravelMode,
) NavigationResult {

	instructions := []string{
		"Inicie sua viagem em " + route.Origin.Name,
	}

	instructions = append(
		instructions,
		generateWaypointInstructions(
			route.Waypoints,
			0,
		)...,
	)

	instructions = append(
		instructions,
		"Chegue ao destino: "+route.Destination.Name,
	)

	duration, _ := EstimateTravelTime(
		route.DistanceKM,
		mode,
	)

	route.DurationMin = duration

	return NavigationResult{
		Route:        route,
		TravelMode:   mode,
		Instructions: instructions,
	}
}

func generateWaypointInstructions(
	waypoints []Location,
	index int,
) []string {

	if index >= len(waypoints) {
		return nil
	}

	current := waypoints[index]

	return append(
		[]string{
			"Passe pelo ponto intermediário: " + current.Name,
		},
		generateWaypointInstructions(
			waypoints,
			index+1,
		)...,
	)
}

// ============================================
// 8. LOCATION SEARCH
// ============================================

type GeocodingProvider struct {
	BaseURL string
	Client  *http.Client
}

type NominatimResult struct {
	DisplayName string `json:"display_name"`
	Latitude    string `json:"lat"`
	Longitude   string `json:"lon"`
}

func NewGeocodingProvider() *GeocodingProvider {
	return &GeocodingProvider{
		BaseURL: "https://nominatim.openstreetmap.org",
		Client: &http.Client{
			Timeout: 15 * time.Second,
		},
	}
}

func (provider *GeocodingProvider) SearchLocation(
	query string,
) ([]Location, error) {

	if strings.TrimSpace(query) == "" {
		return nil, errors.New("informe uma localidade")
	}

	endpoint := provider.BaseURL +
		"/search?q=" +
		url.QueryEscape(query) +
		"&format=jsonv2&limit=10&addressdetails=1"

	request, err := http.NewRequest(
		http.MethodGet,
		endpoint,
		nil,
	)

	if err != nil {
		return nil, err
	}

	request.Header.Set(
		"User-Agent",
		"WorldGPS/1.0",
	)

	response, err := provider.Client.Do(request)

	if err != nil {
		return nil, err
	}

	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		return nil, fmt.Errorf(
			"erro de geocodificação: HTTP %d",
			response.StatusCode,
		)
	}

	var results []NominatimResult

	if err := json.NewDecoder(response.Body).Decode(&results); err != nil {
		return nil, err
	}

	return convertSearchResults(results, 0), nil
}

func convertSearchResults(
	results []NominatimResult,
	index int,
) []Location {

	if index >= len(results) {
		return nil
	}

	latitude, latErr := strconv.ParseFloat(
		results[index].Latitude,
		64,
	)

	longitude, lonErr := strconv.ParseFloat(
		results[index].Longitude,
		64,
	)

	if latErr != nil || lonErr != nil {
		return convertSearchResults(results, index+1)
	}

	name := results[index].DisplayName

	return append(
		[]Location{
			{
				Name: name,
				Coordinate: Coordinate{
					Latitude:  latitude,
					Longitude: longitude,
				},
			},
		},
		convertSearchResults(results, index+1)...,
	)
}

// ============================================
// 9. REVERSE GEOCODING
// ============================================

func (provider *GeocodingProvider) ReverseGeocode(
	coordinate Coordinate,
) (Location, error) {

	if err := ValidateCoordinate(coordinate); err != nil {
		return Location{}, err
	}

	endpoint := fmt.Sprintf(
		"%s/reverse?lat=%f&lon=%f&format=jsonv2",
		provider.BaseURL,
		coordinate.Latitude,
		coordinate.Longitude,
	)

	request, err := http.NewRequest(
		http.MethodGet,
		endpoint,
		nil,
	)

	if err != nil {
		return Location{}, err
	}

	request.Header.Set("User-Agent", "WorldGPS/1.0")

	response, err := provider.Client.Do(request)

	if err != nil {
		return Location{}, err
	}

	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		return Location{}, fmt.Errorf(
			"erro de localização: HTTP %d",
			response.StatusCode,
		)
	}

	var result struct {
		DisplayName string `json:"display_name"`
	}

	if err := json.NewDecoder(response.Body).Decode(&result); err != nil {
		return Location{}, err
	}

	return Location{
		Name: result.DisplayName,
		Coordinate: coordinate,
	}, nil
}

// ============================================
// 10. NEARBY LOCATION
// ============================================

func IsNearby(
	a Coordinate,
	b Coordinate,
	maxDistance float64,
) (bool, error) {

	if maxDistance < 0 {
		return false, errors.New("distância máxima inválida")
	}

	distance, err := CalculateDistance(a, b)

	if err != nil {
		return false, err
	}

	return distance <= maxDistance, nil
}

// ============================================
// 11. HTTP API
// ============================================

type GPSService struct {
	Geocoding *GeocodingProvider
}

func NewGPSService() *GPSService {
	return &GPSService{
		Geocoding: NewGeocodingProvider(),
	}
}

func (service *GPSService) SearchHandler(
	writer http.ResponseWriter,
	request *http.Request,
) {

	query := request.URL.Query().Get("q")

	locations, err := service.Geocoding.SearchLocation(query)

	if err != nil {
		http.Error(
			writer,
			err.Error(),
			http.StatusBadGateway,
		)
		return
	}

	writeJSON(writer, locations)
}

func (service *GPSService) RouteHandler(
	writer http.ResponseWriter,
	request *http.Request,
) {

	var input struct {
		Origin      Location   `json:"origin"`
		Destination Location   `json:"destination"`
		Waypoints   []Location `json:"waypoints"`
		TravelMode  TravelMode `json:"travel_mode"`
	}

	if err := json.NewDecoder(request.Body).Decode(&input); err != nil {
		http.Error(
			writer,
			"requisição inválida",
			http.StatusBadRequest,
		)
		return
	}

	if err := ValidateTravelMode(input.TravelMode); err != nil {
		http.Error(
			writer,
			err.Error(),
			http.StatusBadRequest,
		)
		return
	}

	route, err := CalculateRoute(
		input.Origin,
		input.Destination,
		input.Waypoints,
	)

	if err != nil {
		http.Error(
			writer,
			err.Error(),
			http.StatusBadRequest,
		)
		return
	}

	result := GenerateInstructions(
		route,
		input.TravelMode,
	)

	writeJSON(writer, result)
}

func writeJSON(
	writer http.ResponseWriter,
	data any,
) {

	writer.Header().Set(
		"Content-Type",
		"application/json",
	)

	if err := json.NewEncoder(writer).Encode(data); err != nil {
		http.Error(
			writer,
			"erro ao gerar resposta",
			http.StatusInternalServerError,
		)
	}
}

// ============================================
// 12. APPLICATION
// ============================================

func main() {

	service := NewGPSService()

	mux := http.NewServeMux()

	mux.HandleFunc(
		"/locations/search",
		service.SearchHandler,
	)

	mux.HandleFunc(
		"/routes",
		service.RouteHandler,
	)

	server := &http.Server{
		Addr:         ":8080",
		Handler:      mux,
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 30 * time.Second,
	}

	fmt.Println("GPS Mundial iniciado na porta 8080")

	if err := server.ListenAndServe(); err != nil &&
		!errors.Is(err, http.ErrServerClosed) {
		panic(err)
	}
}