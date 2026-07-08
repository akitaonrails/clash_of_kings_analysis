--@author:mm
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCBLoadFile = CCBLoadFile
local CCLoadSprite = CCLoadSprite
local ArmedRankController = ArmedRankController

--class
local ArmedSkillEffectCell = class("ArmedSkillEffectCell",
    function()
        -- return cc.LayerColor:create()
        return cc.Layer:create()
    end
)

--fields
ArmedSkillEffectCell.m_skillIcon = nil --CCSafeObject<CCNode>
ArmedSkillEffectCell.m_skillLevel = nil --CCSafeObject<CCLabelIF>
ArmedSkillEffectCell.m_skillName = nil --CCSafeObject<CCLabelIF>
ArmedSkillEffectCell.m_skillDesc = nil --CCSafeObject<CCLabelIF>

--functions
function ArmedSkillEffectCell:create(skillId) --cell|string
    local ret = ArmedSkillEffectCell.new()
    if (ret and ret:initView(skillId)) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedSkillEffectCell:initView(skillId)
    if CCBLoadFile("ArmedSkillEffectCell_Lua.ccbi", self) == nil then
        return false
    end
    
    local skillDic = ArmedRankController:call("getInstance"):call("getArmedSkillDic") --dict*
    local skillInfo = skillDic:objectForKey(skillId) --ArmedSkillInfo*
    
    if (skillInfo ~= nil) then
        self.m_skillLevel:setString("LV." .. skillInfo:call("getLevel"))
        self.m_skillName:setString(skillInfo:call("getName"))
        self.m_skillDesc:setString(skillInfo:call("getDesc"))
        local icon = CCLoadSprite:createSprite(skillInfo:call("getPic"))
        self.m_skillIcon:addChild(icon)
    end
    return true
end

return ArmedSkillEffectCell






