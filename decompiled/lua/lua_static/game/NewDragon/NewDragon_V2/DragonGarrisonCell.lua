local DragonGarrisonCell = class("DragonGarrisonView",function ()
	return cc.Layer:create()
end)

DragonGarrisonCell.__index = DragonGarrisonCell

local DragonColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}

function DragonGarrisonCell:create(idx)
	local cell = DragonGarrisonCell.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonGarrisonCell_ui"):create(cell)
	return cell 
end

function DragonGarrisonCell:refreshCell( info, idx )       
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
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("K_touxiangkuang02.png")
        if (sf) then
            self.ui.m_circleSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "K_touxiangkuang02.png"))
        end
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
    end

end

function DragonGarrisonCell:onButtonClick()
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
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self.uuid),"DragonUid")
            DragonController:call("dragonCancelGarrisonForLua",dict)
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

        local function confirm()
            DragonController:call("changeActiveDragon", self.uuid)
        end
        YesNoDialog:show(getLang("164564", CCCommonUtilsForLua:call("getNameById", self.baseId)), confirm)


    end
end
function DragonGarrisonCell:onEnterFrame()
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

function DragonGarrisonCell:onEnter()
    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
    self:onEnterFrame()
end

function DragonGarrisonCell:onExit()
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end
return DragonGarrisonCell