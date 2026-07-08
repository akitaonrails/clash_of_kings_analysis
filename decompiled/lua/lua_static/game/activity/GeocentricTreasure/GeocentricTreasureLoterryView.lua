-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-探宝tab

local GeocentricTreasureLoterryView = class("GeocentricTreasureLoterryView", function() 
    return cc.Layer:create() 
end)

-- local stoneId = 36005781
local loterryNum1 = 1
local loterryNum2 = 10
local MAXLEVEL = 5
local HoePic = {
    "HoeWhite.png",
    "HoeGreen.png",
    "HoeBlue.png",
    "HoeOrange.png",
    "HoeGold.png",
}

function GeocentricTreasureLoterryView:create(data)
    local view = GeocentricTreasureLoterryView.new()
    Drequire("game.activity.GeocentricTreasure.GeocentricTreasureLoterryView_ui"):create(view, 0)
    view.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    if view:initView(data) then 
        return view 
    end
end

function GeocentricTreasureLoterryView:initView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:initParticle()
    self.ui.m_LvUpNode:setVisible(false)
    self.ui.m_pNodePre:setVisible(false)
    self.ui.m_upHoeNode:setSwallowsTouches(true)
    self.nowHoeLevel = math.tonumber(self.m_data.level) + 1
    local curHoe = HoePic[self.nowHoeLevel]
    if curHoe then
        self.ui.m_curHoe:setSpriteFrame(CCLoadSprite:call("loadResource", curHoe))
    end
    self.ui.m_lvLabel:setString(getLang("194002", self.nowHoeLevel))
    self.ui.m_previewLabel:setString(getLang("350405"))
    if self.nowHoeLevel < MAXLEVEL then
        self.ui.m_levelUpPerLabel:setString(getLang("9461200", self.m_data.levelUpPer) .. "%")
    else
        self.ui.m_levelUpPerLabel:setVisible(false)
        self.ui.m_HoeLvUpButton:setEnabled(false)
        self.ui.m_HoeMaxButton:setVisible(true)
    end
    self.ui.m_lv1Label:setString(getLang("194002", 1))
    self.ui.m_lv2Label:setString(getLang("194002", 2))
    self.ui.m_lv3Label:setString(getLang("194002", 3))
    self.ui.m_lv4Label:setString(getLang("194002", 4))
    self.ui.m_lv5Label:setString(getLang("194002", 5))
    self.ui.m_timeNode:setVisible(false)
    local levelData = self.m_data.levelConfigArray[self.nowHoeLevel]
    if levelData then 
        self.lotteryPrice = tonumber(levelData.lotteryPrice)
        self.m_levelUpPrice = tonumber(levelData.levelUpPrice)
        self.ui.m_lvUpNumLabel:setString("x"..levelData.levelUpPrice)
        self.ui.m_lotteryCostNum1:setString("x"..levelData.lotteryPrice)
        local lotteryPrice2 = tostring(tonumber(levelData.lotteryPrice) * loterryNum2 / loterryNum1)
        self.ui.m_lotteryCostNum2:setString("x"..lotteryPrice2)
    end
    self.ui.m_hoeDesLabel:setString(getLang("9461195"))
    self.ui.m_resetHoeDes:setString(getLang("9461453"))
    self.ui.m_btnLotOneLabel:setString(getLang("9461197", loterryNum1))
    self.ui.m_btnLotTenLabel:setString(getLang("9461197", loterryNum2))

    self:initRwdNode()
    self:refreshView()
    return true
end

function GeocentricTreasureLoterryView:initParticle( )
    local particle = ParticleController:call("createParticle", "ShengWangTa_1")
    if particle then
        self.ui.m_particle:removeAllChildren()
        self.ui.m_particle:addChild(particle)
    end
    self.ui.m_animLevelHoe:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/GoldDigTreasure_face.json"
    local atlas = rootPath .. "sk_GoldDigTreasure_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animLevelUp = IFSkeletonAnimation:call("create", json, atlas)
        if self.animLevelUp then
            self.animLevelUp:setAnimation(0, "animation", true)
            self.ui.m_animLevelHoe:addChild(self.animLevelUp)
        end
    end
end

function GeocentricTreasureLoterryView:initRwdNode()
    local selectEvent = utils.getEventClass():new()
    selectEvent:add(self.refreshSelect,self)
    self.m_selectEvent = selectEvent

    local function selectCb(idx)
        return self.selectIdx == tonumber(idx)
    end

    self.rwdNodeTbl = {}
    for idx = 1, MAXLEVEL do
        local nodeName = "m_rwdNode" .. tostring(idx)
        local params = {
            selectEvent = selectEvent,
            levelData = self.m_data.levelConfigArray[idx],
            idx = idx,
            nowHoeLevel = self.nowHoeLevel,
            selectCb = selectCb,
            ctl = self.ctl,
        }
        local rwdNode = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureLotteryNode"):create(params)
        self.ui[nodeName]:addChild(rwdNode)
        table.insert(self.rwdNodeTbl, rwdNode)
    end
end

function GeocentricTreasureLoterryView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
end

function GeocentricTreasureLoterryView:refreshRwdNode()
    if table.isNilOrEmpty(self.rwdNodeTbl) then
        return
    end
    for _,node in ipairs(self.rwdNodeTbl) do
        node:refreshNode(self.nowHoeLevel)
    end
    for idx = 1, MAXLEVEL do    
        local bgName = "m_bgLevelHoe" .. tostring(idx)
        local sf = CCLoadSprite:call("getSF", "circleBG.png")
        if idx == self.nowHoeLevel then
            local nodeName = "m_sprLevelHoe" .. tostring(idx)
            if self.animLevelUp then
                self.animLevelUp:setPosition(self.ui[nodeName]:getPosition())
            end
            sf = CCLoadSprite:call("getSF", "BG_tubiaokuang01.png")
            self.ui[bgName]:setScale(0.7) 
        else
            self.ui[bgName]:setScale(1)
        end
        if sf then
            self.ui[bgName]:setSpriteFrame(sf) 
        end
    end
end

function GeocentricTreasureLoterryView:refreshView()
    local levelUpData = self.ctl:getLevelUpData()
    if levelUpData then
        if levelUpData.levelUpSuccessFlag == "1" then
            self.nowHoeLevel = math.tonumber(levelUpData.level) + 1
            local curHoe = HoePic[self.nowHoeLevel]
            if curHoe then
                self.ui.m_curHoe:setSpriteFrame(CCLoadSprite:call("loadResource", curHoe))
            end
            self.ui.m_lvLabel:setString(getLang("194002", self.nowHoeLevel))
            if self.nowHoeLevel < MAXLEVEL then
                self.ui.m_levelUpPerLabel:setString(getLang("9461200", levelUpData.levelUpPer) .. "%")
            else
                self.ui.m_levelUpPerLabel:setVisible(false)
                self.ui.m_HoeLvUpButton:setEnabled(false)
                self.ui.m_HoeMaxButton:setVisible(true)
            end
            local levelData = self.m_data.levelConfigArray[self.nowHoeLevel]
            if levelData then 
                self.lotteryPrice = tonumber(levelData.lotteryPrice)
                self.m_levelUpPrice = tonumber(levelData.levelUpPrice)
                self.ui.m_lvUpNumLabel:setString("x"..levelData.levelUpPrice)
                self.ui.m_lotteryCostNum1:setString("x"..levelData.lotteryPrice)
                local lotteryPrice2 = tostring(tonumber(levelData.lotteryPrice) * loterryNum2 / loterryNum1)
                self.ui.m_lotteryCostNum2:setString("x"..lotteryPrice2)
            end
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600237"))
        else
            self.ui.m_levelUpPerLabel:setString(getLang("9461200", levelUpData.levelUpPer) .. "%")
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600238"))
        end
        self.ctl:resetLevelUpData()
    end

    if self.m_data and self.m_data.levelConfigArray then
        local config = self.m_data.levelConfigArray[self.nowHoeLevel]
        self.m_lotteryCurrType = config and config.lotteryCurrType or "3"
        self.m_lotteryCurrId = config and config.lotteryCurrId or "36005781"
        self.m_levelUpCurrType = config and config.levelUpCurrType or "3"
        self.m_levelUpCurrId = config and config.levelUpCurrId or "36005781"
    end
    self.m_lotteryCurComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_lotteryCurrType,self.m_lotteryCurrId)
    self.m_levelUpCurComp = utils.getExtendClass("currencyComponent"):create(nil,self.m_levelUpCurrType,self.m_levelUpCurrId)
    local picFrame1 = utils.getSafeSpriteFrame( self.m_lotteryCurComp:getIcon(), 'icon_StoneJing_face.png' )
    if picFrame1 then
        self.ui.m_lotteryIcon1:setSpriteFrame(picFrame1)
        self.ui.m_lotteryIcon2:setSpriteFrame(picFrame1)
    end
    local picFrame2 = utils.getSafeSpriteFrame( self.m_levelUpCurComp:getIcon(), 'icon_StoneJing_face.png' )
    if picFrame2 then
        self.ui.m_upperIcon:setSpriteFrame(picFrame2)
    end
    self.count = self.m_lotteryCurComp:getNum()
    self.ui.m_stoneNumLabel:setString(getLang("9461452", self.count))
    local labelSize = self.ui.m_stoneNumLabel:getContentSize()
    self.ui.m_addBtn:setPositionX(350 + labelSize.width / 2)

    self:refreshRwdNode()
end

function GeocentricTreasureLoterryView:showLevelUpAnim()
    if self.animationObj then
        self.playAnimation = true
        self.animationObj:setAnimation(0, "animation", false)
    end
end

function GeocentricTreasureLoterryView:onEnter()
    registerScriptObserver(self, self.refreshView, "GeocentricTreasureLottery_refresh")
    self.ctl.m_levelUpEvent:add(self.showLevelUpAnim, self)
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
end

function GeocentricTreasureLoterryView:onExit()
    unregisterScriptObserver(self, "GeocentricTreasureLottery_refresh")
    self.ctl.m_levelUpEvent:remove(self.showLevelUpAnim, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GeocentricTreasureLoterryView:onCleanup( )
    self.m_selectEvent:remove(self.refreshSelect,self)
end

function GeocentricTreasureLoterryView:onLotteryBtn1( )
    if self.count < self.lotteryPrice then 
        LuaController:flyHint("", "", getLang("9461456"))
        return
    end
    self.ctl:reqLottery(loterryNum1)
end

function GeocentricTreasureLoterryView:onLotteryBtn2( )
    local lotteryPriceMore = self.lotteryPrice * loterryNum2 / loterryNum1
    if self.count < lotteryPriceMore then 
        LuaController:flyHint("", "", getLang("9461456"))
        return
    end
    self.ctl:reqLottery(loterryNum2)
end

function GeocentricTreasureLoterryView:onHoeLvUpClick( )
    if self.count < self.m_levelUpPrice then 
        LuaController:flyHint("", "", getLang("9461456"))
        return
    end

    local saveTime = cc.UserDefault:getInstance():getStringForKey("GEOTREASURE_DRAW_TIPS_SHOW", "")
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getTimeStamp()
        if curTime < saveTime then
            self.ctl:reqLevelUp()
            return
        end
    end
    local function callback()
        self.ctl:reqLevelUp()
    end 
    local params = {strTip = getLang("9461454"), 
                    strCheckIsNotShowToday = "GEOTREASURE_DRAW_TIPS_SHOW",
                    onOkChkCallback = callback}
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
    PopupViewController:addPopupView(view)

end

function GeocentricTreasureLoterryView:onBtnLvUpClose( )
    self.ui.m_LotteryBtn1:setEnabled(true)
    self.ui.m_LotteryBtn2:setEnabled(true)
    self.ui.m_LvUpNode:setVisible(false)
end

function GeocentricTreasureLoterryView:onBtnOpenLvUp( )
    self.ui.m_LotteryBtn1:setEnabled(false)
    self.ui.m_LotteryBtn2:setEnabled(false)
    self.ui.m_LvUpNode:setVisible(true)
end

function GeocentricTreasureLoterryView:onClickRewardPreview( )
    local view = Drequire("game.activity.GeocentricTreasure.GeocentricTreasurePreview"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function GeocentricTreasureLoterryView:prepareData()
    if table.isNilOrEmpty(self.rwdDataTbl) then
        self.rwdDataTbl = {}
        for idx = 1, MAXLEVEL do
            local params = {}
            local levelData = self.m_data.levelConfigArray[idx]
            params.title = getLang('9461476', levelData.level + 1, levelData.circle)
            local reward = self.ctl:getRewards(levelData.lotteryReward)
            params.rwdData = reward.data
            table.insert(self.rwdDataTbl, params)
        end
    end
end

function GeocentricTreasureLoterryView:onClickBtnInfo()
    self:prepareData()
    local viewClass = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView")
    local view = viewClass:create(self.rwdDataTbl)
    PopupViewController:addPopupView(view)
end

function GeocentricTreasureLoterryView:onAddClick(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local viewIns = ItemGetMethodView:create(self.m_lotteryCurrId)
    if viewIns then
        PopupViewController:call("addPopupView", viewIns)
        viewIns:handleEmpty(getLang("9440329"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "",getLang('9440329'))
    end
end

return GeocentricTreasureLoterryView