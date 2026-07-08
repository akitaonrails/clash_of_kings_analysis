

local DoubleDragonGarrisonCell = class("DoubleDragonGarrisonCell",function ()
	return cc.Layer:create()
end)

DoubleDragonGarrisonCell.__index = DoubleDragonGarrisonCell

local DragonColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}

function DoubleDragonGarrisonCell:create(idx)
	local cell = DoubleDragonGarrisonCell.new()
	Drequire("game.NewDragon.NewDragon_V2.DoubleDragonGarrisonCell_ui"):create(cell)
	return cell 
end

function DoubleDragonGarrisonCell:refreshCell( info, idx )       
	self.uuid = info.uuid
    self.baseId = info.baseId
    self.obtain = info.obtain
	self.ui.m_iconNode:removeAllChildren()
	
	self.ui.m_talentLabel:setString("power")
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end
    local name = dragonInfo:call("getName")
    self.ui.m_nameLabel:setString(getLang(name))
    self.ui.m_gradeSpr:setVisible(false)
    local level = dragonInfo:call("getLevel")
    self.ui.m_LvTxt:setString(getLang("169628",tostring(level)))
    self.ui.m_talentLabel:setString(CC_CMDITOA(dragonInfo:call("getPower")))

    local picName = dragonInfo:call("getHeadPic")
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
    if (sf) then
        self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 100, true)
    end
    --是否为升阶龙
    local dragonGrade = dragonInfo:call("getGrade")
    if dragonGrade >= 1 then
        self.ui.m_circleSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "doubledragon_bg_icon_04.png"))
    end
    --是否已经升阶
    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), level) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        if dragonStage > 0 then
            self.ui.m_gradeSpr:setVisible(true)
        end
    end
    --切换底色
    local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", self.baseId, "color"))
    local sprBG = DragonColor[color+1]
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
    if sf then
        self.ui.m_colorSprite:setSpriteFrame(sf)
    end

    local flag = tonumber(dragonInfo:call("getUseFlag")) --当前龙是否使用中:0:未激活;1:激活中
    self.flag = flag
    if flag == 1 then   	
    	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_huanganniu.png")
    	self.ui.m_btnLabel:setString(getLang("4200141"))
    else
    	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_lvanniu.png")
    	self.ui.m_btnLabel:setString(getLang("4200140"))    	
    end

    local isMatch = dragonInfo:call("getInMarch")

    if isMatch then
        CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_hongse.png")
        self.ui.m_btnLabel:setString(getLang("169608"))
        self.ui.m_Button:setEnabled(false)
    else
        self.ui.m_Button:setEnabled(true)
    end

	if dragonInfo:call("getState") == DragonState.Hatching or dragonInfo:call("getState") == DragonState.Hatched then
        local picName = dragonInfo:call("getEggPic")
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        if (sf) then
            self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 100, true)
        end
        CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_hongse.png")
        if dragonInfo:call("getState") == DragonState.Hatching then
            self.ui.m_btnLabel:setString(getLang("164556"))--164556 孵化中
        else
            self.ui.m_btnLabel:setString(getLang("164600"))--可孵化
        end

        self.ui.m_btnLabel:setVisible(true)
        self.ui.m_Button:setVisible(true)
        self.ui.m_activeButtonBg:setVisible(false)
        self.ui.m_activeButtonIcon:setVisible(false)
        self.ui.m_activeButton:setVisible(false)
        self.ui.m_activeBuildButtonBg:setVisible(false)
        self.ui.m_activeBuildButtonIcon:setVisible(false)
        self.ui.m_activeBuildButton:setVisible(false)
    else
        self.ui.m_btnLabel:setVisible(false)
        self.ui.m_Button:setVisible(false)
        self.ui.m_activeButtonBg:setVisible(false)
        self.ui.m_activeButtonIcon:setVisible(true)
        self.ui.m_activeButton:setVisible(true)
        self.ui.m_activeBuildButtonBg:setVisible(false)
        self.ui.m_activeBuildButtonIcon:setVisible(true)
        self.ui.m_activeBuildButton:setVisible(true)
    end

    local buildUuid = dragonInfo:call("getBuildingUuid")
    if flag == 1 then
        if buildUuid == "" then 
            self.ui.m_activeButtonBg:setVisible(true)
        else
            self.ui.m_activeBuildButtonBg:setVisible(true)
        end
    end
end

function DoubleDragonGarrisonCell:onActiveGarrisonBuildingClick()
    local function confirm()
        DragonController:call("activeBuildGarrison", self.uuid, "419000001")
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    local name = dragonInfo:call("getName")
    local dialog = getLang("52512722", getLang(name)) --  - 52512722=确认将{0}设置为护城龙？\n\n提示：护城龙的技能增益仅在守城战中生效，且会直接参与防守城堡的战斗。
    self:checkActiveCondition(dialog, "52512726", true, confirm, false)
end

function DoubleDragonGarrisonCell:onButtonClick()
    -- local function cancelActive()
    --     local dict = CCDictionary:create()
    --     dict:setObject(CCString:create(self.uuid),"DragonUid")
    --     DragonController:call("dragonCancelGarrisonForLua",dict)
    -- end
	local function confirm()
        DragonController:call("changeActiveDragon", self.uuid)
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    local name = dragonInfo:call("getName")
    local dialog = getLang("52512721", getLang(name)) --  - 52512721=确认将{0}设置为驻守龙？\n\n提示：驻守龙的技能增益在进攻或防守战中均生效，但不直接参与战斗。
    self:checkActiveCondition(dialog, "52512725", false, confirm, true)
end

function DoubleDragonGarrisonCell:checkActiveCondition(dialog, useDialog, checkBuildUuid, confirmCallback, izhushou)
    if self.obtain == 1 then
		--龙蛋 ?
		local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
		if dragonInfo ~= nil and dragonInfo:call("getState") == DragonState.Hatching then
			PropSpeedupView:call("show", 1, 0, 0, 3, DragonController:call("getDragonIndexByUuid", self.uuid), dragonInfo:call("getHatchFinishTime"))
            return
        end
        if dragonInfo ~= nil and dragonInfo:call("getState") == DragonState.Hatched then
            DragonController:call("dragonHatchingFinish", self.uuid)
            return
        end

        if dragonInfo:call("getUseFlag") == 1 then
            if dragonInfo:call("getBuildingUuid") ~= "" then --当前为护城龙
                if izhushou then 
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512729")) --52512729=该龙已设置为护城龙，请取消后再设置为驻守龙
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512726")) --52512726=该龙已设置为护城龙
                end
            else
                --当前为驻守龙
                if izhushou then 
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512725")) --52512725=该龙已设置为驻守龙
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512728")) --52512728=该龙已设置为驻守龙，请取消后再设置为护城龙
                end
            end
            return
        end

        if dragonInfo:call("getInMarch") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("164580"))
            return
        end
        if not CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
            local activeInfo = DragonController:call("getActiveDragonInfo")
            if activeInfo == nil then
                return
            end
        end

        YesNoDialog:show(dialog, confirmCallback)
    end
end

function DoubleDragonGarrisonCell:onEnterFrame()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") == DragonState.Hatching then
        local now = LuaController:call("getTimeStamp")
        local left = dragonInfo:call("getHatchFinishTime") - now
        local total = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", dragonInfo:call("getBaseId"), "hatch_time"))
        if left <= 0 then
            DragonController:call("updateDragonInfoByUuid", self.uuid)
            return
        else
            --是否加入倒计时
            --TODO
        end       
    end
    if dragonInfo:call("getState") == DragonState.Hatched then
        self.ui.m_btnLabel:setString(getLang("164600"))--可孵化
    end
    if dragonInfo:call("getState") ~= DragonState.Hatching then
        if self.entry ~= nil then
            local scheduler = cc.Director:getInstance():getScheduler()
            scheduler:unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

function DoubleDragonGarrisonCell:onEnter()
    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
    self:onEnterFrame()
end

function DoubleDragonGarrisonCell:onExit()
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

return DoubleDragonGarrisonCell