---
Template: Guide
Name: HypergraphDimension
Title: Dimension of a Hypergraph
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/HypergraphDimension
Description: Neighborhood volumes and ball growth, the Wolfram-Hausdorff dimension read from volume scaling, fitting a growth exponent, Myrheim-Meyer estimators on causal sets, spectral dimension from the graph Laplacian, the dimension of a simplicial complex, and the test spaces of known dimension an estimator is calibrated against
Keywords: [dimension, hypergraph dimension, dimension estimator, Hausdorff dimension, Wolfram-Hausdorff dimension, ball growth, neighborhood volume, shell area, coordination sequence, volume scaling, log differences, growth exponent, curve fitting, Myrheim-Meyer dimension, ordering fraction, causal set dimension, spectral dimension, graph Laplacian, Weyl law, inductive dimension, simplicial complex, metric dimension, sprinkling, grid graph, hyperbolic tiling]
RelatedGuides: [DiscreteGeometry, DiscreteCurvature, GeodesicsAndDistance, GaugeFieldsOnGraphs, SyntheticGeometry, CausalSets, RelativityAndFoliations, WolframModels, Visualization]
Links: ["[The technical introduction to the Wolfram Physics Project](https://www.wolframphysics.org/technical-introduction/)", "[Graphs & Networks guide](https://reference.wolfram.com/language/guide/GraphsAndNetworks.html)"]
---

## Abstract

The dimension of a hypergraph is read off the rate at which its balls grow: the number of
vertices within each distance of a vertex, the exponent in that growth, and the fit that
recovers it. Estimators of that exponent on a spatial, causal or branchial graph take several
forms: the Wolfram-Hausdorff dimension from neighborhood volumes; the Myrheim-Meyer dimension
of a causal set from its ordering fraction; the spectral dimension from the graph Laplacian;
and the inductive dimension of the simplicial complex a graph or hypergraph generates. Lattices,
sprinklings into flat and curved manifolds, and hyperbolic tilings are the test spaces of known
dimension against which an estimator is calibrated.

## Functions

### Neighborhood Volumes and Ball Growth

- `NeighborhoodGraph` (WL) the ball of a given radius around a vertex, as a graph
- [`GraphNeighborhoodVolumes`](https://resources.wolframcloud.com/FunctionRepository/resources/GraphNeighborhoodVolumes/) (WFR) the volumes of successively larger neighborhoods around the vertices of a spatial, causal or branchial graph, the growth from which dimension is read
- [`HypergraphNeighborhoodVolumes`](https://resources.wolframcloud.com/FunctionRepository/resources/HypergraphNeighborhoodVolumes/) (WFR) the volumes of successively larger neighborhoods around the vertices of a hypergraph, ignoring the directedness of its connections
- `VertexEccentricity` (WL) the greatest distance from a vertex, the radius at which its ball profile ends

- `GraphDistance` (WL), `GraphDistanceMatrix` (WL), `MeanGraphDistance` (WL), `VertexCount` (WL), `EdgeCount` (WL), `Nearest` (WL), `VertexDegree` (WL), `Subgraph` (WL), …

### Dimension from Volume Scaling

- [`LogDifferences`](https://resources.wolframcloud.com/FunctionRepository/resources/LogDifferences/) (WFR) the logarithmic differences of a list, the dimension estimate at each radius of a neighborhood volume sequence
- [`WolframHausdorffDimension`](https://resources.wolframcloud.com/FunctionRepository/resources/WolframHausdorffDimension/) (WFR) the Wolfram-Hausdorff dimension of a graph and its associated properties
- [`VolumeGrowthObservables`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/RiemannianInfrageometry/VolumeGrowth.wl) (WolframInstitute/InfraGeometry) dimension and scalar curvature fitted to the ball and sphere growth at a vertex, returned with the profiles, quotients and fit windows
- [`DimensionCurvatureFit`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/RiemannianInfrageometry/VolumeGrowth.wl) (WolframInstitute/InfraGeometry) dimension and scalar curvature fitted to log-difference quotients by Bishop-Gromov regression
- [`LocalDimensionality`](https://github.com/maxitg/OrientedGraph/blob/master/OrientedGraph.wl) (OrientedGraph) the dimensionality near a vertex of an oriented graph, from the growth of a ball of a given radius

### Fitting a Growth Exponent

- `FindFit` (WL) a power law fitted to a ball volume sequence, whose exponent is the dimension
- `LinearModelFit` (WL) the regression of log volume on log radius, with the standard error of its slope
- `ListLogLogPlot` (WL) volume against radius on logarithmic axes, where a power law is a straight line
- [`RaggedMeanAround`](https://resources.wolframcloud.com/FunctionRepository/resources/RaggedMeanAround/) (WFR) the mean with uncertainty of corresponding elements of volume profiles of different lengths
- `MeanAround` (WL) the mean of the per-vertex dimension estimates with its uncertainty
- `Histogram` (WL) the distribution of dimension estimates over the vertices of a state

- `Fit` (WL), `NonlinearModelFit` (WL), `Around` (WL), `Differences` (WL), `Accumulate` (WL), `Interpolation` (WL), `FindLinearRecurrence` (WL), `ListLinePlot` (WL), `ListLogPlot` (WL), `ListPlot` (WL), `ListStepPlot` (WL), `Median` (WL), `StandardDeviation` (WL), `Quantile` (WL), …

### Myrheim-Meyer and Causal Dimension

- [`MyrheimMeyerDimension`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/MyrheimMeyerDimension.html) (WolframInstitute/PureMath) the Myrheim-Meyer dimension estimate of a finite poset, the dimension whose expected sprinkling ordering fraction matches the ordering fraction of the poset
- [`MyrheimMeyerOrderingFraction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/MyrheimMeyerOrderingFraction.html) (WolframInstitute/PureMath) the expected ordering fraction of a Poisson sprinkling into an interval of Minkowski space of a given dimension
- [`CausalSetInvariants`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetInvariants.html) (WolframInstitute/PureMath) the exact invariants of a finite causal set as an association, among them its element count, relation count and ordering fraction
- [`CausalDensityDimension`](https://github.com/maxitg/SetReplace/blob/master/Documentation/SymbolsAndFunctions/UtilityFunctions/CausalDensityDimension.md) (SetReplace) the dimension of the region of a causal graph between two vertices, estimated by the Myrheim-Meyer algorithm

- [`SprinklingIntervalAbundance`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/SprinklingIntervalAbundance.html) (WolframInstitute/PureMath), [`PosetOrderDimension`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/PosetOrderDimension.html) (WolframInstitute/PureMath), [`TwoDimensionalOrderQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/TwoDimensionalOrderQ.html) (WolframInstitute/PureMath), …

### Spectral Dimension

- `KirchhoffMatrix` (WL) the graph Laplacian whose eigenvalue counting function gives the spectral dimension
- `Eigenvalues` (WL) the Laplacian spectrum from which the heat kernel and the Weyl counting function are formed
- [`LaplacianSpectrum`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/LaplacianSpectrum.html) (WolframInstitute/PureMath) the exact eigenvalues of the Kirchhoff matrix of a simple undirected graph, listed with multiplicity
- [`GraphSpectrum`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/GraphSpectrum.html) (WolframInstitute/PureMath) the exact eigenvalues of the adjacency matrix of a simple undirected graph
- [`AlgebraicConnectivity`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/AlgebraicConnectivity.html) (WolframInstitute/PureMath) the second smallest Laplacian eigenvalue, the spectral gap that sets the diffusion scale
- [`GraphRandomWalk`](https://resources.wolframcloud.com/FunctionRepository/resources/GraphRandomWalk/) (WFR) a discrete or continuous time random walk on a graph, the return probabilities a spectral dimension is read from

- `AdjacencyMatrix` (WL), `MatrixExp` (WL), `Eigenvectors` (WL), `SparseArray` (WL), …

### Dimension of a Simplicial Complex

- [`GraphComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) (WolframInstitute/DiscreteGeometry) the clique complex of a graph up to a given dimension
- [`HypergraphComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Hypergraph.wl) (WolframInstitute/DiscreteGeometry) the downward-closed simplicial complex generated by the hyperedges of a hypergraph
- [`ComplexInductiveDimension`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) (WolframInstitute/DiscreteGeometry), [`ComplexDimensions`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) (WolframInstitute/DiscreteGeometry) the inductive dimension of a simplicial complex, the mean of the inductive dimensions of its vertices
- [`AbstractSimplicialComplex`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/AbstractSimplicialComplex.html) (WolframInstitute/PureMath) a simplicial complex as an explicit object, the domain of the dimension counts
- [`FVector`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/FVector.html) (WolframInstitute/PureMath) the number of simplices of each dimension in a complex
- [`FaceVector`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) (WolframInstitute/DiscreteGeometry) the f-vector of a simplicial complex, the count of faces in each dimension
- `MeshCellCount` (WL) the number of mesh cells of each dimension
- `RegionDimension` (WL) the geometric dimension of a region, the continuum value a graph estimate approaches

- `MeshCells` (WL), `MeshRegion` (WL), `RegionEmbeddingDimension` (WL), `FindClique` (WL), …

### Test Spaces of Known Dimension

- `GridGraph` (WL) the grid graph of given side lengths, the flat comparison lattice of integer dimension
- `TorusGraph` (WL) the torus graph of given side lengths, a flat lattice without boundary
- [`OrientedGridGraph`](https://github.com/maxitg/OrientedGraph/blob/master/OrientedGraph.wl) (OrientedGraph) the oriented grid graph with a given number of vertices in each direction, optionally wrapped around into a torus
- `HypercubeGraph` (WL) the hypercube graph, whose ball growth saturates at its own dimension
- [`FlatManifoldToGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/FlatManifoldToGraph/) (WFR) a random spatial graph from points sprinkled into a flat Riemannian manifold
- [`IntrinsicCurvedManifoldToGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/IntrinsicCurvedManifoldToGraph/) (WFR), [`ExtrinsicCurvedManifoldToGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/ExtrinsicCurvedManifoldToGraph/) (WFR) random spatial graphs from points sprinkled into a Riemannian manifold of given intrinsic or extrinsic curvature
- [`RegularHyperbolicTilingGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/RegularHyperbolicTilingGraph/) (WFR) the graph of a regular hyperbolic tiling, a negatively curved test space
- [`InfraSubstrate`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/InfraSubstrate.wl) (WolframInstitute/InfraGeometry) a named example substrate graph at a small, medium or large size
- `SpatialGraphDistribution` (WL) a distribution of random spatial graphs on points sprinkled into a region
- `DiscretizeRegion` (WL) a mesh of a region, whose connectivity graph carries the region's dimension
- [`GromovHausdorffDistance`](https://resources.wolframcloud.com/FunctionRepository/resources/GromovHausdorffDistance/) (WFR) how far a test space sits from a graph in the metric sense, the calibration distance between them
- [`HGEvolve`](https://www.wolframcloud.com/obj/nikm/DeployedResources/Paclet/WolframInstitute/HypergraphRewriteEngine/Documentation/ref/HGEvolve.html) (WolframInstitute/HypergraphRewriteEngine) an evolution started from a generated space of known topology, its `"Grid"`, `"Cylinder"`, `"Torus"`, `"Sphere"`, `"Klein"` and `"Mobius"` initial conditions, whose states a dimension estimate is checked against

- `MeshConnectivityGraph` (WL), `DelaunayMesh` (WL), `NearestNeighborGraph` (WL), `BuckyballGraph` (WL), `CayleyGraph` (WL), `CompleteKaryTree` (WL), `KaryTree` (WL), `RandomGraph` (WL), …

### WolframInstitute/DiscreteGeometry

- [WolframInstitute/DiscreteGeometry](https://github.com/WolframInstitute/DiscreteGeometry) a paclet of discrete differential geometry on graphs, hypergraphs and simplicial complexes, built around the dimension of a complex and the filtrations read across it
- [`ComplexDimension`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexDimension`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the maximal simplex dimension of a complex, and the dimension of a simplex, one less than the number of its vertices
- [`HVector`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`GVector`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the h-vector of a complex, derived from its f-vector, and the g-vector of its first differences
- [`LinkComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the link of a simplex in a complex
- [`InducedSubcomplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`VertexDeletion`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the subcomplex induced on a vertex subset, and a complex with a vertex and its incident simplices removed
- [`ComplexUnion`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`ComplexIntersection`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`ComplexDifference`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the closure of the union of two complexes, the simplices they share, and the closure of the simplices of one not in the other
- [`FacetGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`PureComplexQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the dual graph of the facets of a complex, adjacent when they share a ridge, and whether every facet has the same dimension
- [`HodgeLaplacianMatrix`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) the square of the Dirac operator, the Hodge Laplacian of the complex
- [`BarycentricRefinement`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) each simplex of a complex or a graph refined, halving the scale at which growth is measured
- [`EnumerateComplexes`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) every simplicial complex on a vertex set up to a given dimension, the space an estimator is calibrated over
- [`RandomFlagComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`RandomSimplicialComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the clique complex of an Erdos-Renyi random graph and a Linial-Meshulam random complex, each up to a given dimension
- [`GraphTopology`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl) the star neighborhoods of a clique complex
- [`VietorisRipsFiltration`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl), [`CechFiltration`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallIntersectionComplex.wl) (WolframInstitute/InfraGeometry) the complexes a point cloud generates as its scale grows, the filtrations a dimension is read across
- [`PersistentHomology`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl) the homology that survives across such a filtration, the holes a scale sweep leaves standing
- [`BettiTable`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl), [`BettiCurves`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl) the Betti numbers of a filtration at each scale, as a table and as curves against the filtration parameter
- [`PersistenceDiagram`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl) the birth and death scales of the homology classes of a filtration, plotted against each other
- [`BettiAssociation`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`EulerBettiConsistencyQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl) the Betti numbers of a complex keyed by dimension, and whether their alternating sum equals its Euler characteristic
- [`MeshComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl), [`ComplexMesh`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl), [`GraphMesh`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl) the simplicial complex a mesh region induces, a mesh region built from a complex with optional coordinates, and a mesh region built from a graph embedding and its cliques up to size four
- [`MeshIncidenceMatrix`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl) the oriented incidence matrix between the cells of a mesh in adjacent dimensions
- [`OrientMeshRegion`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl), [`OrientableMeshRegionQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl) a mesh with its top dimensional cells oriented consistently, and whether such an orientation exists, tested through the connectivity of its oriented adjacency
- [`HighlightComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Mesh.wl) a complex drawn as a mesh with chosen simplices highlighted

- [`SimplexCardinalities`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexCardinality`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexList`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexFacets`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexVertexList`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SkeletonComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexStar`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexCore`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexBoundary`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexClosure`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Experimental.wl), [`ComplexJoin`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`GraphSuspension`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Graph.wl), [`FaceGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexIncidenceMatrix`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexEulerCharacteristic`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`IndexComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplicialComplexQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/SimplicialSet.wl), [`ContractibleQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplicialMap`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`DehnSommervilleQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`PersistenceIntervals`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl), [`VietorisRipsComplex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl), [`VietorisRipsThresholdGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/TDA.wl), [`ComplexGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexHypergraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexDual`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexBones`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexWalls`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexFrames`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexSphereQ`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexOrbit`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexMirror`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexStarSphere`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexCoreSphere`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`MatrixColumns`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexPolynomial`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`ComplexFermiCharacteristic`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`PoincarePolynomial`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexIndex`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexSign`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplexWeight`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`FaceMatrix`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SignMatrix`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/DiscreteGeometry.wl), [`SimplicialData`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/SimplicialSet.wl), …

### WolframInstitute/InfraGeometry

- [WolframInstitute/InfraGeometry](https://github.com/WolframInstitute/InfraGeometry) a paclet of synthetic geometry and point-set topology on graphs, built around ball growth and the topologies their balls generate
- [`LogDifferenceQuotients`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/RiemannianInfrageometry/VolumeGrowth.wl) the successive log-difference quotients of a growth profile, the local dimension estimate at each radius
- [`MetricDimension`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/Experimental/Coordinatization.wl) the metric dimension of a graph, the size of a smallest resolving set
- [`BranchingSequenceTree`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/ExampleGraphs.wl) the rooted tree whose offspring count depends only on depth, a growth profile fixed by construction
- [`BallTopology`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallTopology.wl), [`ContinuousMapQ`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallTopology.wl) the topology generated by the balls of a graph, and whether a map between two such topologies is continuous

- [`BallIntersectionBifiltration`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallIntersectionComplex.wl), [`BallIntersectionFiltrationValue`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallIntersectionComplex.wl), [`InflateGraph`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/ExampleGraphs.wl), [`InflatedVertex`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/Usage.wl), [`TopologicalClosure`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraTopology/BallTopology.wl), [`InfraSubstrateCode`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/InfraSubstrate.wl), [`SierpinskiGraph`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/ExampleGraphs.wl), [`BetheGraph`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/ExampleGraphs.wl), [`TessellationGraph`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/InfraSubstrates/TessellationGraph.wl), …

### Wolfram Function Repository

- [`HypergraphNeighborhoods`](https://resources.wolframcloud.com/FunctionRepository/resources/HypergraphNeighborhoods/) all the neighborhoods of a hypergraph up to a given distance
- [`GraphCoordinationSequence`](https://resources.wolframcloud.com/FunctionRepository/resources/GraphCoordinationSequence/) the number of vertices at each distance in a symmetric graph
- [`GeneralizedGridGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/GeneralizedGridGraph/) a grid graph with a chosen direction along each dimension
- [`HexagonalGridGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/HexagonalGridGraph/) the graph of a hexagonal grid, a flat two-dimensional lattice
- [`TriangularLatticeGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/TriangularLatticeGraph/) the graph of a triangular lattice, a flat two-dimensional test space
- [`GeodesicSphereGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/GeodesicSphereGraph/) the graph of a geodesic sphere of a given order
- [`HyperbolicTilingGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/HyperbolicTilingGraph/) example graphs of hyperbolic tilings, whose ball volumes grow exponentially
- [`KleinBottleGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/KleinBottleGraph/) a grid graph in the shape of a Klein bottle
- [`ParametricManifoldToGraph`](https://resources.wolframcloud.com/FunctionRepository/resources/ParametricManifoldToGraph/) the graph associated with a parametric description of a manifold
- [`SimplicialHomologyGroup`](https://resources.wolframcloud.com/FunctionRepository/resources/SimplicialHomologyGroup/) the homology groups of a simplicial complex, the Betti numbers and torsion of a complex built on a hypergraph
- [`KirchhoffTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/KirchhoffTensor/) the Kirchhoff tensor, the Laplacian of an arbitrary hypergraph
- [`FlatSpacetimeSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/FlatSpacetimeSprinkling/) random causal graphs from sprinkling points into flat Minkowski spacetime
- [`CurvedSpacetimeSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/CurvedSpacetimeSprinkling/) random causal graphs from sprinkling points into a spacetime with a specified algebraic curvature function
- [`CurvedSpacetimeRegionSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/CurvedSpacetimeRegionSprinkling/) random causal graphs from sprinkling points into a specified region of a curved spacetime

- [`HyperbolicTiling`](https://resources.wolframcloud.com/FunctionRepository/resources/HyperbolicTiling/), [`ModularTessellation`](https://resources.wolframcloud.com/FunctionRepository/resources/ModularTessellation/), [`FindLinearRecurrenceEquations`](https://resources.wolframcloud.com/FunctionRepository/resources/FindLinearRecurrenceEquations/), [`FindNestedTransientRepeat`](https://resources.wolframcloud.com/FunctionRepository/resources/FindNestedTransientRepeat/), …

### Wolfram Community

- [Comparing common dimension estimators for hypergraph](https://community.wolfram.com/t/17907) the Myrheim-Meyer, Wolfram-Hausdorff and mean-shortest-path dimension estimators compared on registry models
- [Analyzing Effects of Dimensional Perturbations in Wolfram Models](https://community.wolfram.com/t/17414) Myrheim-Meyer dimension estimates of causal diamonds and of subregions of a Wolfram model
- [Exploring the dimensionality of Wolfram Models](https://community.wolfram.com/t/16362) the dimensionality of a model against the number of steps it has run, from random walks on its graph
- [Weyl's law and The Wolfram Model of physics](https://community.wolfram.com/t/16380) Weyl's law, heat kernels and graph spectra on the graphs underlying a Wolfram model
- [Dimension Algorithm and Dimension Tensor in Wolfram Model](https://community.wolfram.com/t/17406) a dimension estimate from the growth rate of a geodesic tube, and the dimension tensor it defines
- [Local Dimension Measure and Rotation Groups in Wolfram Models](https://community.wolfram.com/t/16330) local and global dimension measures on a hypergraph, and the rotation groups they expose
- [Interpreting the distributions of dimensions in the Wolfram Models](https://community.wolfram.com/t/16355) the distribution of local dimension estimates across the vertices of a model
- [Dimension decay in the early universe](https://community.wolfram.com/t/18453) dimension estimates through the first steps of an evolution, across enumerated rules
- [Geometric constructions in discrete non-integer dimensional spaces](https://community.wolfram.com/t/17409) geometric constructions on graphs whose estimated dimension is not an integer
- [Identifying homogeneity in hypergraphs via approximate isomorphism](https://community.wolfram.com/t/19410) statistical uniformity of a hypergraph read from its lists of dimension estimates
- [Explorations of the hypergraph wm44586](https://community.wolfram.com/t/16424) local dimensionality and curvature measured across one registry model
