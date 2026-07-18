module CEAUncertaintySidecar

using JSON3
using Scruff
using Scruff.Algorithms
using Scruff.Models
using Scruff.SFuncs

const SIGNALS = (
    :retrieval_agreement,
    :citation_quality,
    :embedding_contract,
    :evidence_density,
)

_get(dict, key, default) = haskey(dict, key) ? dict[key] : default

function load_fixture(path::AbstractString)
    return JSON3.read(read(path, String), Dict{String, Any})
end

function evidence_signals(fixture::Dict{String, Any})
    measurements = _get(fixture, "measurements", Dict{String, Any}())
    embedding = _get(fixture, "embedding", Dict{String, Any}())
    citations = _get(fixture, "citations", Dict{String, Any}())
    claims = _get(fixture, "claims", Dict{String, Any}())

    postgres_hits = Int(_get(measurements, "backend_postgres_hit_count", 0))
    solr_hits = Int(_get(measurements, "backend_solr_hit_count", 0))
    total_results = Int(_get(measurements, "unified_search_total_results", 0))
    fused_results = Int(_get(measurements, "unified_search_fused_results", 0))
    citation_count = Int(_get(citations, "count", 0))
    unresolved = Int(_get(citations, "unresolved_locator_count", 0))
    missing_refs = Int(_get(citations, "missing_claim_reference_count", 0))
    claim_count = Int(_get(claims, "count", 0))

    return Dict{Symbol, Bool}(
        :retrieval_agreement => postgres_hits > 0 && solr_hits > 0,
        :citation_quality => citation_count > 0 && unresolved == 0 && missing_refs == 0,
        :embedding_contract =>
            lowercase(String(_get(embedding, "model_family", ""))) == "mxbai" &&
            Int(_get(embedding, "embedding_dimensions", 0)) == 1024 &&
            _get(embedding, "mock_embedding", true) == false,
        :evidence_density => total_results > 0 && fused_results > 0 &&
            citation_count >= claim_count && claim_count > 0,
    )
end

function support_table()
    table = Dict{Tuple{Bool, Bool, Bool, Bool}, Vector{Float64}}()
    for retrieval in (false, true), citations in (false, true),
        embedding in (false, true), density in (false, true)

        positives = count(identity, (retrieval, citations, embedding, density))
        p_supported =
            positives == 4 ? 0.97 :
            positives == 3 ? 0.82 :
            positives == 2 ? 0.45 :
            positives == 1 ? 0.12 : 0.03
        table[(retrieval, citations, embedding, density)] =
            [1.0 - p_supported, p_supported]
    end
    return table
end

function network()
    retrieval = Flip(0.75)()(:retrieval_agreement)
    citations = Flip(0.85)()(:citation_quality)
    embedding = Flip(0.90)()(:embedding_contract)
    density = Flip(0.70)()(:evidence_density)
    support = DiscreteCPT([false, true], support_table())()(:support_sufficient)

    variables = Variable[retrieval, citations, embedding, density, support]
    graph = VariableGraph(support => [retrieval, citations, embedding, density])
    return InstantNetwork(variables, graph)
end

function run_sidecar(fixture_path::AbstractString)
    fixture = load_fixture(fixture_path)
    signals = evidence_signals(fixture)
    net = network()
    runtime = Runtime(net)
    evidence = Dict{Symbol, Score}(
        signal => HardScore(signals[signal]) for signal in SIGNALS
    )
    alg = ThreePassBP()
    infer(alg, runtime, evidence)

    support = get_node(net, :support_sufficient)
    p_supported = probability(alg, runtime, support, true)

    return Dict{String, Any}(
        "measurement_type" => "scruff_cea_uncertainty_sidecar",
        "query" => _get(fixture, "query", ""),
        "endpoint" => _get(fixture, "endpoint", ""),
        "signals" => Dict(String(k) => v for (k, v) in signals),
        "support_sufficient_probability" => p_supported,
        "policy_boundary" => "advisory_measurement_only",
    )
end

function main(args = ARGS)
    default_fixture = joinpath(
        @__DIR__,
        "fixtures",
        "cea_unified_search_sample.json",
    )
    fixture_path = isempty(args) ? default_fixture : args[1]
    report = run_sidecar(fixture_path)
    println(JSON3.write(report))
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end

end
