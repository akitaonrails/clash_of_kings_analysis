-- 福利礼盒活动 主页面

local WelfareGiftBoxView = class("WelfareGiftBoxView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function WelfareGiftBoxView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"WelfareGiftBoxView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onClickBtnTask", "onClickBtnGetBoxReward", "onClickBtnUpgrade"})
	self:initView()
end

function WelfareGiftBoxView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "WelfareGiftBox_face")
    self.upgradeTimes = 1
    self.crystalGold = 1
    self:initTableView()
    self.endTime = 0
    self:getMgrIns():getInitViewEventEvent():add(self.updateView,self)
    utils.attachBackFrom(self,self:getMgrIns():getActId())

    self.bmLabel = cc.LabelBMFont:create('x', "pve_fnt_boss.fnt")
    self.bmLabel:setColor(cc.c3b(255,255,255))
    self.bmLabel:setScale(0.8)
    self.bmLabel:setPosition(ccp(-15, 3))
    self.ui.m_nodeRed1:addChild(self.bmLabel)

    self:getMgrIns():reqData()
    return true
end

function WelfareGiftBoxView:updateView(data)
    self.m_data = data

    local finNum, unGetRwNum = self:getMgrIns():getTaskStatusNum()
    self.bmLabel:setString("x" .. atoi(data.cakeNum))
    self.ui.m_lblRedPot2:setString(unGetRwNum)
    self.ui.m_nodeRed1:setVisible(atoi(data.cakeNum) > 0)
    
    local boxData = self:getMgrIns():getGiftBoxDataByLevelId(data.cakeLevelId)
    self:setTableViewDataSource("m_tableView", boxData)

    local curBoxData = self:getMgrIns():getNowBoxGiftData(data.cakeLevelId)
    if not table.isNilOrEmpty(curBoxData) then
        self.ui.m_btnText1:setString(getLang("9461622"))
        self.ui.m_btnText2:setString(getLang("9461623"))
        self.ui.m_btnText3:setString(getLang("9461626"))
        self.ui.m_btnText4:setString("x" .. curBoxData.crystalGold)
        self.upgradeTimes = atoi(curBoxData.costNum) - atoi(data.levelUpNum)
        self.ui.m_limitDes1:setString(getLang('9461624', math.max(0, self.upgradeTimes)))
        self.ui.m_limitDes2:setString(getLang('9461625', PlayerInfoController:getCrystalGold()))
        self.crystalGold = atoi(curBoxData.crystalGold)
    
        local sf1 = utils.getSafeSpriteFrame( curBoxData.picBig, "blankFrame.png" )
        self.ui.m_sprBoxBig:setSpriteFrame(sf1)
        self.ui.m_sprBoxBig:setScale(340 / self.ui.m_sprBoxBig:getContentSize().width)
    
        local sf2 = utils.getSafeSpriteFrame( "diamond.png", "blankFrame.png" )
        self.ui.m_sprCrystal:setSpriteFrame(sf2)
        self.ui.m_sprCrystal:setScale(40 / self.ui.m_sprCrystal:getContentSize().width)

        self:addSpineAni(curBoxData.level)
        self.ui.m_btnUpgrade:setEnabled(not curBoxData.isLast)
    end

    self.endTime = self:getMgrIns():getActivityEndAt()
    self.ui.m_btnTask:setVisible(true)
    self.ui.m_btnGetBoxReward:setVisible(true)
    self.ui.m_btnUpgrade:setVisible(true)
    self.ui.m_nodeRed2:setVisible(unGetRwNum > 0)
    self.ui.m_btnGetBoxReward:setEnabled(atoi(data.cakeNum) > 0)

    self:updateTimer()
end

function WelfareGiftBoxView:addSpineAni(level)
    self.ui.m_sprBoxAni:removeAllChildren()
    local json = string.format( "welfaregiftbox%s.json", level) 
    local atlas = string.format( "sk_welfaregiftbox%s.atlas", level)
    local animationName = "animation"
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local jsonFile = rootPath .. json
    local atlasFile = rootPath .. atlas
    if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
        local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setScale(1.5)
            animationObj:setAnimation(0, animationName, true)
            self.ui.m_sprBoxAni:addChild(animationObj)
        end
    else
        self.ui.m_sprBoxBig:setVisible(true)
    end
end


function WelfareGiftBoxView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableView", 
		"game.activity.WelfareGiftBox.WelfareGiftBoxNode", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
        6, "WelfareGiftBoxNode")
end

function WelfareGiftBoxView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function WelfareGiftBoxView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.WelfareGiftBox.WelfareGiftBoxMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function WelfareGiftBoxView:refreshToolNum()
    self.ui.m_limitDes2:setString(getLang('9461625', PlayerInfoController:getCrystalGold()))
end

function WelfareGiftBoxView:onCleanup()
    self:getMgrIns():getInitViewEventEvent():remove(self.updateView,self)
end

function WelfareGiftBoxView:onEnter()
	registerScriptObserver(self, self.refreshToolNum, MSG_REFREASH_TOOL_DATA)
	registerScriptObserver(self, self.refreshToolNum, PAYMENT_COMMAND_RETURN)

    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461657"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function WelfareGiftBoxView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function WelfareGiftBoxView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461634")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function WelfareGiftBoxView:onClickBtnTask()
    local view = Drequire("game.activity.WelfareGiftBox.WelfareGiftBoxTaskView"):create()
    PopupViewController:addPopupView(view)
    LogController:postEventLog("WelfareGiftBox", {tag = "openTask",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
end

function WelfareGiftBoxView:onClickBtnGetBoxReward()
	self:getMgrIns():reqCakeReward()
end

function WelfareGiftBoxView:onClickBtnUpgrade()
    local ownCrystalGold = PlayerInfoController:getCrystalGold()
    local maxUpgradeTimes = math.floor(ownCrystalGold / atoi(self.crystalGold))
    local canUpTimes = math.min(maxUpgradeTimes, self.upgradeTimes)
    local canUseCrystalGold = math.min(ownCrystalGold, canUpTimes * self.crystalGold)
    if  canUpTimes <= 0 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
        PopupViewController:call("addPopupView", view)
    elseif canUpTimes <= 1 then
        self:getMgrIns():reqUpgradeCake(1)
    else
        local  data = {
            minNum = self.crystalGold,
            maxNum = canUseCrystalGold,
            content = "9461671",
            contentNum = 1,
            btn1Name = getLang("571540", canUseCrystalGold),
            btn2Name = getLang("101274"),
            isSupportMaxBtn = true,
            okCallBack = function (num)
                local times = math.floor(num / atoi(self.crystalGold))
                local curView = PopupViewController:call("getCurrentPopupView")  
                PopupViewController:call("removePopupView", curView)
                self:getMgrIns():reqUpgradeCake(times)
            end
        }

        local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
        PopupViewController:addPopupView(view)    
    end
end

function WelfareGiftBoxView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self.endTime, function(last)
        local strTmp = getLang("133083") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt1:setString(strTmp)
        else
            self.ui.m_timeActTxt1:setString(getLang("164056", format_time(last)))
        end
    end)
end

return WelfareGiftBoxView