

local CommonShader = CommonShader or {}
CCLoadSprite:call("doResourceByCommonIndex", 208, true)

CommonShader.func = {}
--local FUNC = CommonShader.func

CommonShader.func["1"] = function (param,parent)
    local IFRoundSprite = Drequire("utils.luaEffect.shaders.IFRoundSprite")
    local spr = IFRoundSprite:create(unpack(param))
    if spr then
        tolua.cast(spr, "cc.Sprite")
        parent:addChild(spr)
        return spr
    end
end
CommonShader.func["2"] = function (param,parent)
    local waveSprite = Drequire("utils.luaEffect.shaders.waveSprite")
    local spr = waveSprite:create(unpack(param))
    if spr then
        tolua.cast(spr, "cc.Sprite")
        parent:addChild(spr)
        return spr
    end
end
function CommonShader:getCommonShaderFunc()
    return CommonShader.func
end


return CommonShader
