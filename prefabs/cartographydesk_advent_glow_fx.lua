local function glowfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("cartographydesk_glowfx")
    inst.AnimState:SetBuild("cartography_desk")
    inst.AnimState:PlayAnimation("idle", true)
    inst.AnimState:SetLightOverride(0.7)
    inst.AnimState:SetFinalOffset(1)

    inst:AddTag("FX")

    inst.entity:SetPristine()

    inst.persists = false

    if not TheWorld.ismastersim then
        return inst
    end

    inst.AnimState:SetFrame(math.random(inst.AnimState:GetCurrentAnimationNumFrames()) - 1)

    return inst
end

--------------------------------------------------------------------------

return Prefab("cartographydesk_advent_glow_fx", glowfn)
