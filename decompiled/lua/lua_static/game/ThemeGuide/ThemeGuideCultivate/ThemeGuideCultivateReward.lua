-- @Author: yanwei
-- @Date: 2022-02-24 16:44:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-24 16:44:08
-- 满级奖励ui
local ThemeGuideCultivateReward = class('ThemeGuideCultivateReward', PopupBaseView)
local ThemeGuideCultivateAttribute = class('ThemeGuideCultivateAttribute', cc.Layer)
local ThemeGuideCultivateMaterial = class('ThemeGuideCultivateMaterial', cc.Node)

local ThemeGuideCultivateController = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController"):getInstance()
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()

function ThemeGuideCultivateReward:create()
    local view = ThemeGuideCultivateReward.new()

    Drequire("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateReward_ui"):create(view, 1)

    if view:initView() then
        return view
    end
end

function ThemeGuideCultivateReward:initView()
     
     CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
  --  CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    self:registerTouch()
    local  petId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel","57691","para1") or "52260942"
    self:initPetNode(petId)
    return true
end

function ThemeGuideCultivateReward:initPetNode(petId)
    local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    local configModel = control:getConfigModel()
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')

    local baseConfig = configModel:getNightPetConfigById(petId)
    -- 宠物
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    self.ui.m_petNode:addChild(aniNode)
    self.ui.m_petName:setString(getLang(baseConfig.name))
    utils.attachBgToLabel(self.ui.m_petName)

    local petTemp = {
        baseConfig = baseConfig,
        level = 1,
    }
    local skillList = petModel:getPetSkillList(petTemp)
    -- local baseList = skillList.base
    local baseList = skillList[1]
    local skillNum = baseList and #baseList or 0
    local nodeSize = 120
    local startPos = - (skillNum - 1) / 2 * 120
    for k,v in ipairs(baseList) do
        local skillTemp = {
            groupId = v.groupId,
            level = 1,
        }
        local _node = Drequire('game.activity.NCPetRank.NCPetRankNode'):create(skillTemp)
        local nodePos = startPos + ( k - 1 ) * nodeSize
        _node:setPositionX(nodePos)
        self.ui.m_petSkillNode:addChild(_node)
    end
end
function ThemeGuideCultivateReward:registerTouch()
    local function touchHandle(eventType, x, y )
		
		if isTouchInside(self.ui.m_pLayerTouch, x, y)  then
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				PopupViewController:call("removePopupView", self)
			end
		end 
	end
	self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
	self.ui.m_pLayerTouch:setTouchEnabled(true)
	self.ui.m_pLayerTouch:setSwallowsTouches(true)
end 
function ThemeGuideCultivateReward:onEnter()
 
end

function ThemeGuideCultivateReward:onExit()
  
end


return ThemeGuideCultivateReward