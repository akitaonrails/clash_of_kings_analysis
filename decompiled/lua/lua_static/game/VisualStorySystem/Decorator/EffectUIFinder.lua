--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    EffectUI actor查找器                                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local EffectUIFinder = class("EffectUIFinder")

--[[********************************************************************************************
 * find -- 查找 EffectUI 装饰器                                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      actor: 查找参数                                                                         *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        返回对应的 EffectUI 装饰器                                                              *
 *                                                                                             *
 *=============================================================================================]]
function EffectUIFinder:find(actor)
    if self.pool == nil then 
        self.pool = {}
    end
    if self.pool[actor] == nil then 
        self.pool[actor] = require("game.VisualStorySystem.Decorator.EffectUIActions").new()
    end
    return self.pool[actor]
end

return EffectUIFinder