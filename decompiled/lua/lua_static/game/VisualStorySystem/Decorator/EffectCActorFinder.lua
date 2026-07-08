--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     Effect actor查找器                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local EffectCActorFinder = class("EffectCActorFinder")

--[[********************************************************************************************
 * find -- 查找 Effect 装饰器                                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      actor: 查找参数                                                                         *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        返回对应的 Effect 装饰器                                                                *
 *                                                                                             *
 *=============================================================================================]]
function EffectCActorFinder:find(actor)
    if self.pool == nil then 
        self.pool = {}
    end
    if self.pool[actor] == nil then 
        self.pool[actor] = require("game.VisualStorySystem.Decorator.EffectCActions").new()
    end
    return self.pool[actor]
end

return EffectCActorFinder