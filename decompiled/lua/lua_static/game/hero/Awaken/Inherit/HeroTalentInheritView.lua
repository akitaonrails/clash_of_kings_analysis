-- 英雄天赋传承界面
local HeroTalentInheritView = class("HeroTalentInheritView", function()
        return PopupBaseView:create()
    end
)
HeroTalentInheritView.__index = HeroTalentInheritView
local HeroManager = require("game.hero.HeroManager")

------------------------------------------ HeroTalentInheritView Start --------------------------------------------

function HeroTalentInheritView:create( skillId,heroId)
    local view = HeroTalentInheritView.new()
    Drequire("game.hero.Awaken.Inherit.HeroTalentInheritView_ui"):create(view, 0)
    if view:initView( skillId,heroId) == false then
        return nil
    end
    return view
end

function HeroTalentInheritView:initView( skillId,heroId)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.itemHasCnt = 0
    self.itemNeedCnt = 0
    self.m_heroId = heroId
    self.m_leftSkillId = skillId
    self.m_rightSkillId = skillId
    self:refreshData()
    self:initLogic()
    return true
end

function HeroTalentInheritView:refreshData()
    local config = HeroManager.getInheritSkillConfig(self.m_leftSkillId)
    if not table.isNilOrEmpty(config) then
        self.ui.m_inheritBtn:setVisible(true)
        self.itemId = config.item_id
        local max_progress = atoi(config.max_progress) or 1
        local info = ToolController:call("getToolInfoByIdForLua", atoi(self.itemId))
        local count = info == nil and 0 or info:call("getCNT")
        local icon = info == nil and "" or info:getProperty("icon")..".png"
        local sf = CCLoadSprite:call("getSF",icon)
        if sf then
            self.ui.m_sprItem:setSpriteFrame(sf)
        end
        self.ui.m_lblPro2:setString(CC_ITOA_K(count))
        local inheritSkill = HeroManager.getHeroInheritSkillInfo(self.m_heroId)
        local progress = 0
        local isFinish = false
        if not table.isNilOrEmpty(inheritSkill) -- 有传承进度的
        and inheritSkill[self.m_leftSkillId] then
            progress = atoi(inheritSkill[self.m_leftSkillId].progress)
            isFinish = atoi(inheritSkill[self.m_leftSkillId].level) == 1 -- 传承完成
            if isFinish then 
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_inheritBtn, getLang("683492"))
                progress = max_progress
            end
        else -- 无传承进度
            progress = 0
        end
        self.ui.m_lblPro1:setString(string.format("%d/%d", progress, max_progress))
        self.ui.m_proSprite:setScaleX(math.min(1, progress/max_progress))
        self.m_rightSkillId = config.new_skill_id
        self.ui.m_inheritBtn:setEnabled(not isFinish and count > 0 and self:getConditionStatus(config.condition1, config.para1))
        self.ui.m_hintText:setString(getLang(config.unlock_desc, config.unlock_desc_para))

        self.itemHasCnt = count
        self.itemNeedCnt = math.max(0, max_progress-progress)
    end
end

function HeroTalentInheritView:getConditionStatus(condition1, para1)
    local isSatisfied = false
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if heroInfo then 
        if condition1 == "1" then -- 英雄等级
            isSatisfied = atoi(heroInfo.level) >=  atoi(para1)
        elseif condition1 == "2" then -- 英雄觉醒等级
            isSatisfied = (tonumber(heroInfo.awakeLevel) or -1) >=  atoi(para1)
        end
    end
    return isSatisfied
end

function HeroTalentInheritView:initLogic()
    self.ui.m_titleText:setString(getLang("683485"))
    local tips = getLang("683490") .. "\n"

    local ainfo = HeroManager.getActiveSkillInfoById(self.m_rightSkillId)

    if nil ~= ainfo and CCCommonUtilsForLua:call("getPropByIdGroup","general_skill", self.m_rightSkillId, "description1") ~= "" then
        local realstr = ainfo:getDesStr()
        self.ui.m_descriptionText:setString(tips .. realstr)
    else
        self.ui.m_descriptionText:setString(tips .. getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_rightSkillId,"description")))
    end

    self:updateMultiValueDes(tips)

    local icon1 = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_leftSkillId,"icon")..".png"
    local iconSpr1 = CCLoadSprite:createSprite(icon1,13)
    iconSpr1:setScale(0.8)
    self.ui.m_picContainer1:addChild(iconSpr1)

    local icon2 = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_rightSkillId,"icon")..".png"
    local iconSpr2 = CCLoadSprite:createSprite(icon2,13)
    iconSpr2:setScale(0.8)
    self.ui.m_picContainer2:addChild(iconSpr2)

end

function HeroTalentInheritView:updateMultiValueDes(tips)
    local level = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_rightSkillId,"max_lv")
    local des_new = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_rightSkillId,"des_new")
    local des_new_value = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",self.m_rightSkillId,"des_new_value")
    if not string.isNilOrEmpty(des_new)
    and not string.isNilOrEmpty(des_new_value) then
        local params = {}
        
        local tblStr = string.split(des_new_value, "|")
        for k, v in ipairs(tblStr) do
            local arr = string.split(v, ";")
            local value = atoi(arr[1]) * (level - 1) + atoi(arr[2])
            if arr[3] == "1" then
                value = value .. "%"
            end
            table.insert(params, value)
        end
        self.ui.m_descriptionText:setString(tips .. getLang(des_new, unpack(params)))
    end
end

function HeroTalentInheritView:onTouchBegan(x, y)
    self.touchInX = x
    self.touchInY = y
    return true
end

function HeroTalentInheritView:onTouchMoved(x, y)

end

function HeroTalentInheritView:onTouchEnded(x, y)
    if touchInside(self.ui.m_clickArea, self.touchInX, self.touchInY) == false then
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    end
end

function HeroTalentInheritView:onEnter()
    registerScriptObserver(self, self.refreshData, "MsgHeroSkillInherit")
    registerScriptObserver(self, self.onInheritSelectedBack, "MsgHeroSkillInheritSelected")
end

function HeroTalentInheritView:onExit()
    unregisterScriptObserver(self, "MsgHeroSkillInherit")
    unregisterScriptObserver(self, "MsgHeroSkillInheritSelected")
end

function HeroTalentInheritView:onInheritOneClick()
    local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
    local view = ToolNumSelectView:create(tostring(self.itemId), math.min(self.itemHasCnt, self.itemNeedCnt), nil, 4 , "221006" , "151774" , true , "MsgHeroSkillInheritSelected" , 1)
    PopupViewController:addPopupView(view)
end

function HeroTalentInheritView:onInheritSelectedBack( ref )
	local tbl = dictToLuaTable(ref)
    if tbl.num then
	    local num = tonumber(tbl.num)
		self:reqInheritSkill(num)
	end
end

function HeroTalentInheritView:reqInheritSkill(num)
    HeroManager.reqInheritSkill(self.m_heroId, self.m_leftSkillId, num)
end

function HeroTalentInheritView:onAddButtonClick()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	PopupViewController:call("addPopupView", view)
end

return HeroTalentInheritView
