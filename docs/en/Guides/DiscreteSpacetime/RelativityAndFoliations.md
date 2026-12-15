---
Template: Guide
Name: RelativityAndFoliations
Title: Relativity and Foliations
Context: WolframInstitute`WolframPhysics`
Paclet: WolframInstitute/WolframPhysics
URI: WolframInstitute/WolframPhysics/guide/RelativityAndFoliations
Description: Sprinklings and triangulations of a spacetime, Lorentz transformations and boosts, foliations and reference frames, observer chains and the coordinates they fix, discrete Cauchy surfaces, scalar field theory on a causal set, and the general-relativistic constructions carried over to a discrete setting
Keywords: [relativity, special relativity, general relativity, Lorentz transformation, boost, Lorentz factor, reference frame, foliation, slice, simultaneity, observer, worldline, chain, sprinkling, Poisson sprinkling, Minkowski spacetime, curved spacetime, triangulation, causal graph, causal set, light cone, light ray, radar coordinates, Bondi k-calculus, Ehlers-Pirani-Schild, Cauchy surface, antichain, spatial topology, retarded Green function, Pauli-Jordan operator, Sorkin-Johnston state, entanglement entropy, metric tensor, ADM decomposition, Einstein equations, black hole, gravitational radiation]
RelatedGuides: [DiscreteSpacetime, CausalSets, CausalGraphs, HypergraphDimension, DiscreteCurvature, GeodesicsAndDistance, Visualization]
Links: ["[The technical introduction to the Wolfram Physics Project](https://www.wolframphysics.org/technical-introduction/)", "[Gravitas on GitHub](https://github.com/WolframInstitute/Gravitas)"]
---

## Abstract

A discrete spacetime carries the relativity of the continuum it approximates: a sprinkling
or a triangulation, which turns a flat or curved spacetime into a finite causal graph; the
Lorentz transformations and boosts relating two states of motion on that graph; the foliations
that cut it into successive moments, each foliation a reference frame; the chains of events an
observer follows and the coordinates they fix; the discrete Cauchy surfaces of a causal set and
the spatial topology a thickened surface presents; the scalar field the causal order alone
propagates, through its retarded Green function, the Pauli-Jordan operator and the
Sorkin-Johnston vacuum; and the general-relativistic constructions, from the metric and its
curvature to the field equations and black hole initial data, carried over to the discrete
setting.

## Functions

### Sprinklings and Triangulations

- [`FlatSpacetimeSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/FlatSpacetimeSprinkling/) (WFR) random causal graphs from sprinkling points into flat Minkowski spacetime
- [`CurvedSpacetimeSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/CurvedSpacetimeSprinkling/) (WFR) random causal graphs from sprinkling points into a spacetime with a specified algebraic curvature function
- [`CurvedSpacetimeRegionSprinkling`](https://resources.wolframcloud.com/FunctionRepository/resources/CurvedSpacetimeRegionSprinkling/) (WFR) the same sprinkling confined to a specified region of a curved spacetime
- `PoissonPointProcess` (WL) the point process a sprinkling draws its events from, at a given density on a region
- `RandomPointConfiguration` (WL) the pseudorandom configuration that process produces in an observation region
- `RandomPoint` (WL) a pseudorandom point in a region, or a list of them, the points of a sprinkling drawn by hand
- `RelationGraph` (WL) the causal graph of a sprinkling, drawn by testing the timelike relation of the metric on each pair of sprinkled points
- [`FlatSpacetimeTriangulation`](https://resources.wolframcloud.com/FunctionRepository/resources/FlatSpacetimeTriangulation/) (WFR) causal graphs from dynamically triangulating flat Minkowski spacetime
- [`CurvedSpacetimeTriangulation`](https://resources.wolframcloud.com/FunctionRepository/resources/CurvedSpacetimeTriangulation/) (WFR) causal graphs from dynamically triangulating a region of a curved spacetime
- [`HGEvolve`](https://www.wolframcloud.com/obj/nikm/DeployedResources/Paclet/WolframInstitute/HypergraphRewriteEngine/Documentation/ref/HGEvolve.html) (WolframInstitute/HypergraphRewriteEngine) an evolution started from its `"Sprinkling"` initial condition, a causal set sprinkled into Minkowski spacetime of one to three space dimensions
- [`SpacetimeGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Graph.wl) (WolframInstitute/DiscreteGeometry), [`SpacetimeTorusGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Graph.wl) (WolframInstitute/DiscreteGeometry) a regular causal diamond lattice of given dimensions, and the periodic lattice on a torus

- `DiscretizeRegion` (WL), `DelaunayMesh` (WL), `MeshRegion` (WL), `RegionBounds` (WL), `Volume` (WL), …

### Lorentz Transformations and Boosts

- [`lorentz`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/CausalFoliations-01.wl) (wolframphysics.org) the Lorentz boost of a spacetime point by a given velocity
- [`LorentzCoordinate2D`](https://resources.wolframcloud.com/FunctionRepository/resources/LorentzCoordinate2D/) (WFR) the spatial and temporal coordinates of a Lorentz-boosted causal graph
- [`WolframModelLorentzFactor`](https://resources.wolframcloud.com/FunctionRepository/resources/WolframModelLorentzFactor/) (WFR) the Lorentz factor of a Lorentz-transformed causal graph of a Wolfram model
- [`boostedEvolution`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-08/BoostedEvolution.wl) (wolframphysics.org) the events of an evolution regrouped into the slices of a boosted foliation
- [`InfraKinematics`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/Usage.wl) (WolframInstitute/InfraCausality) the Knuth kinematics of target chains relative to a reference chain, their energy, momentum, mass and velocity

### Foliations and Reference Frames

- [`GraphFoliations`](https://resources.wolframcloud.com/FunctionRepository/resources/GraphFoliations/) (WFR) the possible foliations of a causal graph into successive slices, the frames an observer can lay on it
- [`CausalHeightFoliation`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalTime/CausalHeight.wl) (WolframInstitute/InfraCausality), [`CausalHeight`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalTime/CausalHeight.wl) (WolframInstitute/InfraCausality) the foliation of a causal graph by the longest-chain height of its events above the sources, and the height it gives each event, the universal time of the graph
- [`foliateWolframModelEvolutionObject`](https://www.wolframcloud.com/obj/wolframphysics/Blogs/FourthParadigm/HelperFunctions) (Writings) an evolution object with its events reordered according to a foliation given as slices of event indices
- [`FoliationViewer`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/CausalViewers.wl) (WolframInstitute/InfraCausality) the slices of that foliation drawn one at a time under a slider, each over the band of slices before it
- [`FoliationDiagram`](https://www.wolframcloud.com/obj/wolframphysics/Blogs/FourthParadigm/HelperFunctions) (Writings) a diagram of a foliation, the reference frame an observer places on a causal graph
- [`GraphFoliationLayout`](https://www.wolframcloud.com/obj/wolframphysics/Blogs/FourthParadigm/HelperFunctions) (Writings) a layout of a graph that places each slice of a foliation on its own level
- [`FoliatedGraph`](https://www.wolframcloud.com/obj/wolframphysics/Blogs/FourthParadigm/HelperFunctions) (Writings) a graph with a foliation drawn over it, its slices marked
- [`drawFoliation`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/FoliationLines.wl) (wolframphysics.org) a graph shown with foliation lines drawn between successive vertex lists
- [`straightFoliationLines`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/FoliationLines.wl) (wolframphysics.org) graphics primitives for a grid of straight foliation lines with given densities and slopes
- [`diamondCausalGraphPlot`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/CausalFoliations-01.wl) (wolframphysics.org) a regular diamond-shaped causal graph of given depth, drawn with its straight foliation lines
- [`regularCausalGraphPlot`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-08/regularCausalGraphPlot.wl) (wolframphysics.org) a regular grid-like causal graph with random extra edges, drawn with straight foliation lines
- [`foliationLines`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-08/regularCausalGraphPlot.wl) (wolframphysics.org) graphics primitives for straight foliation lines, with separate styles for the two families
- [`foliationGraphics`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-08/QM-foliations-01.wl) (wolframphysics.org) foliation line graphics for a graph and its vertex lists, with optional gaps between the slices
- [`caFoliationLines`](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-07/CausalGraph-Foliation.wl) (wolframphysics.org) foliation lines of the light cone shape, for the causal graph of a cellular automaton
- [Causal foliations programs](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/CausalFoliations-01.wl) (wolframphysics.org) the technical introduction program file with regular diamond-shaped causal graphs, straight foliation lines and the Lorentz boost of a spacetime point
- [Foliation lines programs](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-05/FoliationLines.wl) (wolframphysics.org) the technical introduction program file that draws foliation lines between the slices of a causal graph
- [Straight foliation programs](https://www.wolframcloud.com/obj/wolframphysics/TechPaper-Programs/Section-08/QM-straightfoliations-01.wl) (wolframphysics.org) the program file that draws straight foliation lines at chosen densities and slopes

### Coordinates and Observer Chains

- [`CausalGraphSimpleChains`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Chains.wl) (WolframInstitute/DiscreteGeometry) the families of simple paths from each source event to each sink event, the candidate worldlines of an observer
- [`CoordinatizeCausalGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Chains.wl) (WolframInstitute/DiscreteGeometry) a time and a space coordinate for each event of a causal graph, read off the proper times of two observer chains
- [`CoordinatizedCausalGraph`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Chains.wl) (WolframInstitute/DiscreteGeometry) the reduced causal graph drawn at those coordinates, with the observer chains highlighted
- [`RadarCoordinates`](https://github.com/WolframInstitute/InfraGeometry/blob/main/InfraGeometry/Kernel/Experimental/Coordinatization.wl) (WolframInstitute/InfraGeometry) the distances from an event to a basis of reference events, the coordinates radar signals assign it
- [`SimpleCausalGraphCoordinates`](https://resources.wolframcloud.com/FunctionRepository/resources/SimpleCausalGraphCoordinates/) (WFR) Cartesian-like coordinates for a simple two-dimensional causal graph
- [`Coordinatize`](https://www.wolframcloud.com/obj/nikm/DeployedResources/Function/Coordinatize) (Wolfram Cloud) the coordinates of the events of a causal graph with respect to an observer chain, with an optional foliation
- [`ChainProjection`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/Usage.wl) (WolframInstitute/InfraCausality) the fraction of the events of one chain whose forward reach lands on another, the projection two observers make of each other

### Discrete Cauchy Surfaces

- [`MaximalAntichains`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/MaximalAntichains.html) (WolframInstitute/PureMath) the antichains no larger antichain contains, the discrete Cauchy surfaces of a causal set
- [`CausalSetThickenedAntichain`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetThickenedAntichain.html) (WolframInstitute/PureMath) a Cauchy surface thickened by past volume, a slab whose thickness is covariant
- [`CausalSetSpatialCover`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetSpatialCover.html) (WolframInstitute/PureMath) the cover of that slab by the causal futures of the surface's own elements
- [`CausalSetSpatialHomology`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetSpatialHomology.html) (WolframInstitute/PureMath) the integer homology of the nerve of that cover, the spatial topology of a discrete Cauchy surface
- [`CausalSetSpatialHomologyStability`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetSpatialHomologyStability.html) (WolframInstitute/PureMath) how that homology moves as the slab thickens, the range over which the topology holds
- [`SpatialReconstruction`](https://github.com/WolframInstitute/DiscreteGeometry/blob/main/DiscreteGeometry/Kernel/Chains.wl) (WolframInstitute/DiscreteGeometry) the spatial relation graph reconstructed from a slice of a causal graph after a number of steps
- [`ADMDecomposition`](https://resources.wolframcloud.com/FunctionRepository/resources/ADMDecomposition/) (WFR) a spacetime metric split into spatial slices with a lapse and a shift, the continuum form of the same slicing

### Field Theory on a Causal Set

- [`CausalSetRetardedGreenFunction`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetRetardedGreenFunction.html) (WolframInstitute/PureMath) the massless retarded Green function of a finite causal set in two dimensions, an exact matrix indexed by its elements
- [`CausalSetPauliJordanOperator`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetPauliJordanOperator.html) (WolframInstitute/PureMath) the Pauli-Jordan operator, the retarded Green function minus its transpose
- [`SorkinJohnstonState`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/SorkinJohnstonState.html) (WolframInstitute/PureMath) the Sorkin-Johnston vacuum two-point function, the positive spectral part of the Pauli-Jordan operator
- [`CausalSetDAlembertian`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PureMath/Documentation/ref/CausalSetDAlembertian.html) (WolframInstitute/PureMath) the wave operator the propagator inverts, a scalar field on a causal set differentiated by weighting the past layers of each event
- `MatrixFunction` (WL) the matrix square root that forms the absolute value of that operator, the other half of the two-point function
- `Eigensystem` (WL) the eigenvalues and eigenvectors that split the same operator into its positive and negative frequency parts
- [`CausalGraphEntanglementEntropyGeneralized`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalGraphEntanglementEntropyGeneralized/) (WFR) the entanglement entropy of a subgraph of a causal graph or a subset of a causal set, by the generalized approach

- `Eigenvalues` (WL), `AntisymmetricMatrixQ` (WL), `HermitianMatrixQ` (WL), `PositiveSemidefiniteMatrixQ` (WL), `ConjugateTranspose` (WL), `Tr` (WL), …

### Gravity in a Discrete Spacetime

- [`MetricTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/MetricTensor/) (WFR) a metric tensor field of a Riemannian or pseudo-Riemannian manifold, the continuum spacetime a sprinkling or a triangulation samples
- [`SolveEinsteinEquations`](https://resources.wolframcloud.com/FunctionRepository/resources/SolveEinsteinEquations/) (WFR) whether a stress-energy tensor field solves the Einstein field equations for a given metric
- [`DiscreteHypersurfaceDecomposition`](https://resources.wolframcloud.com/FunctionRepository/resources/DiscreteHypersurfaceDecomposition/) (WFR) a Riemannian or pseudo-Riemannian manifold decomposed into a union of discrete hypersurfaces
- [`HGEvolve`](https://www.wolframcloud.com/obj/nikm/DeployedResources/Paclet/WolframInstitute/HypergraphRewriteEngine/Documentation/ref/HGEvolve.html) (WolframInstitute/HypergraphRewriteEngine) an evolution started from its `"BrillLindquist"` initial condition, points sampled from the spatial geometry around two black holes of given masses and separation

### WolframInstitute/Gravitas

- [WolframInstitute/Gravitas](https://github.com/WolframInstitute/Gravitas) a paclet of computational general relativity, from the metric and its curvature tensors to the Einstein and ADM evolution equations
- [`SolveADMEquations`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/SolveADMEquations.wl) whether an ADM decomposition of a spacetime solves the ADM evolution equations
- [`ADMStressEnergyDecomposition`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/ADMStressEnergyDecomposition.wl) a stress-energy tensor split along an ADM slicing into the energy density, the momentum density and the spatial stress
- [`SolveElectrovacuumEinsteinEquations`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/SolveElectrovacuumEinsteinEquations.wl) whether a metric together with an electromagnetic field solves the electrovacuum Einstein field equations
- [`WeylTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/WeylTensor.wl) the Weyl conformal curvature tensor field, the trace-free part of the Riemann tensor
- [`SchoutenTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/SchoutenTensor.wl) the Schouten tensor field, the trace-adjusted Ricci tensor of a conformal decomposition
- [`BachTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/BachTensor.wl) the Bach tensor field, the conformally invariant curvature of a four-dimensional manifold
- [`ElectrograviticTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/ElectrograviticTensor.wl) the electrogravitic tidal tensor, the electric part of the Weyl tensor along an observer congruence
- [`ElectromagneticTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/ElectromagneticTensor.wl) the electromagnetic field strength tensor field over a manifold
- [`AngularMomentumTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/AngularMomentumTensor.wl) the relativistic angular momentum tensor field of a matter distribution
- [`AngularMomentumDensityTensor`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/AngularMomentumDensityTensor.wl) the angular momentum density tensor field, the local source of that angular momentum
- [`DiscreteHypersurfaceGeodesic`](https://github.com/WolframInstitute/Gravitas/blob/main/Gravitas/Kernel/DiscreteHypersurfaceGeodesic.wl) the geodesics of a discrete hypersurface, the paths a free particle follows on it

### Wolfram Function Repository

- [`RicciTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/RicciTensor/) the Ricci curvature tensor field of a Riemannian or pseudo-Riemannian manifold
- [`RiemannTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/RiemannTensor/) the Riemann curvature tensor field, the full curvature of the connection
- [`EinsteinTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/EinsteinTensor/) the Einstein curvature tensor field, the geometric side of the field equations
- [`ChristoffelSymbols`](https://resources.wolframcloud.com/FunctionRepository/resources/ChristoffelSymbols/) the Christoffel symbols of the Levi-Civita connection of a metric
- [`StressEnergyTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/StressEnergyTensor/) a stress-energy tensor field over a manifold, the matter side of the field equations
- [`ExtrinsicCurvatureTensor`](https://resources.wolframcloud.com/FunctionRepository/resources/ExtrinsicCurvatureTensor/) the extrinsic curvature tensor field of a submanifold, the bending a spatial slice carries in the spacetime around it
- [`SolveVacuumEinsteinEquations`](https://resources.wolframcloud.com/FunctionRepository/resources/SolveVacuumEinsteinEquations/) whether a manifold solves the vacuum Einstein field equations
- [`SolveVacuumADMEquations`](https://resources.wolframcloud.com/FunctionRepository/resources/SolveVacuumADMEquations/) whether an ADM decomposition solves the vacuum ADM evolution equations
- [`CausalGraphEntanglementEntropyNaive`](https://resources.wolframcloud.com/FunctionRepository/resources/CausalGraphEntanglementEntropyNaive/) the entanglement entropy of a subgraph of a causal graph by the naive approach
- [`FoliationClass`](https://resources.wolframcloud.com/FunctionRepository/resources/FoliationClass/) the foliation set generated from a causal graph
- [`SetPartitions`](https://resources.wolframcloud.com/FunctionRepository/resources/SetPartitions/) all partitions of a set into blocks, the raw material of a foliation enumeration

### WolframInstitute/InfraCausality

- [WolframInstitute/InfraCausality](https://github.com/WolframInstitute/InfraCausality) a paclet for causal structure and special relativity on finite causal graphs, its constructs read and drawn through the measurement functions of WolframInstitute/InfraGeometry
- [`InfraWorldline`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraWorldline.wl), [`RandomInfraWorldline`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraWorldline.wl) the worldlines between two events, every saturated chain from one to the other, and a uniform draw of them
- [`InfraTimelikeGeodesic`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraTimelikeGeodesic.wl), [`RandomInfraTimelikeGeodesic`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraTimelikeGeodesic.wl) the timelike geodesics between two events, the longest chains joining them, and a uniform draw of them
- [`InfraCausalFuture`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraCausalFuture.wl), [`InfraCausalPast`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraCausalFuture.wl) the causal future and past of an event, optionally cut at a proper time
- [`InfraFutureLightCone`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraLightCone.wl), [`InfraPastLightCone`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraLightCone.wl) the future and past light cones of an event, whose members are its outgoing and incoming light rays
- [`InfraCausalDiamond`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraCausalDiamond.wl) the causal diamond of two events, the future of the first intersected with the past of the second
- [`ChainLightReach`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/KnuthKinematics.wl) the joint future light front of a chain, the union of the outgoing light rays of its events
- [`InfraMessageFunction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/InfraMessageFunction.wl), [`RandomInfraMessageFunction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/EPSSelections.wl) the message relation from one observer to another, the Ehlers-Pirani-Schild signal map, and its monotone single-valued selections
- [`InfraEchoFunction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/InfraMessageFunction.wl), [`RandomInfraEchoFunction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/EPSSelections.wl) the round trip of light from one observer to another and back, and the echo functions it admits
- [`EPSMessageAxiomQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/EPSAxioms.wl), [`EPSRadarAxiomQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/EPSAxioms.wl) whether the message axiom and the radar axiom of Ehlers, Pirani and Schild hold exactly on a causal graph
- [`InfraRadarCoordinates`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/InfraRadarCoordinates.wl) the radar coordinates an observer gives the events between its ticks, radar time and radar distance
- [`BondiKFactor`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl) the Bondi k-factor of a relative velocity, the Doppler ratio a light signal picks up between two worldlines
- [`LorentzFactor`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl), [`Rapidity`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl) the Lorentz factor and the rapidity of a velocity, the factor read from its k-factor
- [`WorldlineAngle`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl), [`ProperTimeScale`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl) the angle of a worldline of given velocity in a Bondi diagram, and the proper time per unit length along it
- [`LightZigzag`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl) the reflection events of light bouncing between the rest worldline and a moving one
- [`BondiClock`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl) two worldlines with a light signal bouncing between them, ticked by proper time
- [`DopplerConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl), [`TimeDilationConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl) the Bondi diagrams of the relativistic Doppler shift and of time dilation
- [`LengthContractionConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl), [`SimultaneityConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl) the Bondi diagrams of length contraction and of the simultaneity two frames disagree on
- [`VelocityAdditionConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl), [`LightClockConstruction`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl) the Bondi diagrams of relativistic velocity addition and of the light clock
- [`BondiViewer`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiFigures.wl) an interactive panel over those constructions, with velocity, light angle and bounce count
- [`LightConeViewer`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/CausalViewers.wl), [`MessageFunctionViewer`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/CausalViewers.wl) a causal graph in which clicking an event highlights its causal cones and light cones, and two observers with the message images of a chosen tick

- [`OutgoingRatio`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl), [`IncomingRatio`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl), [`BondiRadarCoordinates`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/BondiKCalculus/BondiKCalculus.wl), [`InfraWorldlineQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraWorldline.wl), [`InfraLightRayQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraLightCone.wl), [`InfraCausalDiamondQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/CausalInfrageometry/InfraCausalDiamond.wl), [`InfraMessageFunctionQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/InfraMessageFunction.wl), [`InfraEchoFunctionQ`](https://github.com/WolframInstitute/InfraCausality/blob/main/InfraCausality/Kernel/EPSAxiomatics/InfraMessageFunction.wl), …

### Wolfram Community

- [Black hole entanglement entropy from causal graphs](https://community.wolfram.com/t/22392) entanglement entropy across a region of a causal graph, and how it tracks the entropy of a branchial graph
- [Comparing Wolfram Model and causal set entanglement entropies](https://community.wolfram.com/t/18460) the spacetime entanglement entropy of causal set theory set against the entropy of a Wolfram model
- [Exploring the AdS/CFT correspondence in discrete spacetimes via tensor networks](https://community.wolfram.com/t/22537) sprinkled anti-de Sitter causal graphs, the geodesic tubes cut out of them and the tensor network entropies they carry
- [Investigating binary black hole merger from rewriting rules in Wolfram Models](https://community.wolfram.com/t/24208) Brill-Lindquist initial data evolved on a spatial graph until two black holes merge
- [Gravitational radiation in discrete spacetimes](https://community.wolfram.com/t/24193) the radiative behavior of discrete spacetime structures under Wolfram model evolution
- [Finding gravitational waves in Wolfram Models](https://community.wolfram.com/t/16376) the search for gravitational waves in the evolution of a Wolfram model
- [Geodesic congruence in causal graphs](https://community.wolfram.com/t/25007) the geodesics between events of a causal graph and the congruences they fall into
- [Relativistic mass transformations from simple causal graph](https://community.wolfram.com/t/17402) Lorentz boosts of the foliation of a causal graph, built on the foliation programs of the technical introduction
- [On motion and special relativity in Wolfram Models](https://community.wolfram.com/t/24206) relativistically coherent Wolfram models, the ones that transform from one reference frame to another
- [The equivalence principle, hyperbolic geometry and gyrogeometry](https://community.wolfram.com/t/24196) Lorentz and Rindler coordinates on causal graph foliations, for accelerated frames
- [Hunting for black holes](https://community.wolfram.com/t/16372) black hole detection in Wolfram models from the causal connection graph
