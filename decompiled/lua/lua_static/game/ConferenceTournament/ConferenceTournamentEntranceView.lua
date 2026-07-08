-- 联盟锦标赛入口界面
local ConferenceTournamentEntranceView = class("ConferenceTournamentEntranceView",
	function()
		return PopupBaseView:create()
	end
)
ConferenceTournamentEntranceView.__index = ConferenceTournamentEntranceView

local MAINSTATE = {
    NONE = -1,
    SIGN = 0,
    MATCH = 2,
    MATCHEND = 4,
    BATTLE = 5,
    LIVE = 6,
    PLAY = 7,
    REST = 8,
}

local ConferenceTournament = -70
local TournamentKey = "ConferenceTournament:march"

function ConferenceTournamentEntranceView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "ConferenceTournament_face")
    local view = ConferenceTournamentEntranceView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentEntranceView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function ConferenceTournamentEntranceView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()

    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local cityLimit = self.ctCtrl.casleLevelLimit

	if cityLimit and mainCityLv < cityLimit then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248327"))
        PopupViewController:call("removeAllPopupView")
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	--跳转加入联盟
	if not playerInfo:call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
	    return
    else
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        local shortName = allianceInfo:getProperty("shortName")
        local name = playerInfo:getProperty("name")
        self.ui.m_lblName:setString(string.format("(%s)%s", shortName, name))
    end
    self.state = MAINSTATE.NONE 
    self.seasonData = {}
    self.ui.m_lblSeasonDes:setVisible(false)
    self.ui.m_btnNcPet:setVisible(isFunOpenByKey('night_pet'))
    self.ctCtrl:updateRedPot(self.ui.m_btnTips, 1, false)
    self.ctCtrl:updateRedPot(self.ui.m_btnReward, 2, false)
    self:addParticle()
    self:setPetIcon()
    self:initMain()
	
	return true
end

function ConferenceTournamentEntranceView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ConferenceTournamentEntranceView:onTipBtnClick()
    self.ctCtrl:updateRedPot(self.ui.m_btnTips, 1, true)
	LuaController:call("showFAQ", "45323")
end

function ConferenceTournamentEntranceView:onClickBattle()
    if self.state == MAINSTATE.NONE 
    or self.state == MAINSTATE.SIGN 
    or self.state == MAINSTATE.MATCH 
    or self.state == MAINSTATE.REST then
        LuaController:flyHint("","",getLang("52248401"))
    else
        if self.canApplyTeam == 0 then
            LuaController:flyHint("","",getLang("52248333"))
        else
            local view = Drequire("game.ConferenceTournament.ConferenceTournamentAgainstView"):create(self.fightStartTime)
            PopupViewController:addPopupInView(view)
        end
    end
    -- 小红点点击
    if self.ui.m_sprRwPot2:isVisible() then
        self.ui.m_sprRwPot2:setVisible(false)
        self.ctCtrl:updateCTRedPotData(nil, nil, false)
        self.ctCtrl:setRedPot2ClickTime()
    end
end
function ConferenceTournamentEntranceView:onClickShare()
    if self.shareLimit > 0 and self.shareNum >= self.shareLimit then
        LuaController:flyHint("","",getLang("52525423"))--今日邀请次数已达上限
        return
    end
    --二次确认
    local text = getLang("52525422")--是否发送报名邀请到联盟频道
    local function confirmFunc()
        self.ui.m_btnShare:setEnabled(false)
        self:reqShare()
    end
    local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)
    
end
function ConferenceTournamentEntranceView:reqShare()
    utils.requestServer( 'allianceTournament.share', 
    {}, nil, function ( tbl )
        self.shareNum = self.shareNum + 1
        self.ctCtrl:shareToChat( self.applyNum ,self.acceptNum)
        self.ui.m_btnShare:setEnabled(true)
    end ,nil)
end

function ConferenceTournamentEntranceView:onClickRankOwn()
    if self.state ==  MAINSTATE.REST then
        LuaController:flyHint("","",getLang("301022"))
        return
    end
    local extpar = {
        state = self.state,
    }
	local view = Drequire("game.ConferenceTournament.ConferenceTournamentRankView"):create(1, extpar)
    PopupViewController:addPopupInView(view)
end

function ConferenceTournamentEntranceView:onClickRankAll()
    if self.state ==  MAINSTATE.REST then
        LuaController:flyHint("","",getLang("301022"))
        return
    end
	local view = Drequire("game.ConferenceTournament.ConferenceTournamentRankView"):create(2)
    PopupViewController:addPopupInView(view)
end

function ConferenceTournamentEntranceView:onClickReward()
    self.ctCtrl:updateRedPot(self.ui.m_btnReward, 2, true)
	local view = Drequire("game.ConferenceTournament.ConferenceTournamentRewardView"):create()
	PopupViewController:addPopupInView(view)
end

function ConferenceTournamentEntranceView:onClickSign()
    if self.mineState == 1 then -- 已报名
        self:onClickRankOwn()
    else
        local view = Drequire("game.CommonPopup.BattleView"):createViewForConferenceTournament(ConferenceTournament, TournamentKey) 
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    end
end

function ConferenceTournamentEntranceView:onClickNcPet()
    LogController:postEventLog("ConferenceTournament", {tag = "onClickNcPet",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    -- 魔物森林魔宠
    local buildConfig = NCSpeBuildingConfig[tostring(FUN_NC_BUILD_FOREST)]
    local isOpen = buildConfig and buildConfig.isOpen and buildConfig.isOpen()
    if not isOpen then 
        return 
    end
    CCCommonUtilsForLua.jumpToTarget("13", FUN_NC_BUILD_FOREST)
    local delayNode = UIComponent:call("getNodeByIndex","UI_world_go")
    runTimeDelayFunc(delayNode,function()
        local view = Drequire('game.NightCity.nightPet.view.NCPetListView'):create()
        PopupViewController:addPopupInView(view)
    end,2)
end

function ConferenceTournamentEntranceView:onClickSeasonDetail()
    LogController:postEventLog("ConferenceTournament", {tag = "onClickSeasonDetail",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    local view = Drequire("game.ConferenceTournament.ConferenceTournamentSeasonDetailView"):create(self.seasonData)
    PopupViewController:addPopupView(view)
end

function ConferenceTournamentEntranceView:onEnterFrame()
    local now = WorldController:call("getInstance"):call("getTime") / 1000
    local timeLeft = 0
    local notIn = false
    self.ui.m_lblNode1:setVisible(true)
    self.ui.m_lblNode2:setVisible(true)
    if self.state == MAINSTATE.SIGN then
        timeLeft = self.applyEndTime - now
        local remain = math.max(timeLeft, 0)
        self.ui.m_lblDes1:setString(getLang("52248339", self.applyNum, self.acceptNum))
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248340", format_time(remain)))
        -- self.ui.m_lblDes2:setString(getLang("52248340", format_time(remain)))
    elseif self.state == MAINSTATE.MATCH then
        timeLeft = self.fightStartTime - now
        local remain = math.max(timeLeft, 0)
        self.ui.m_lblDes1:setString(getLang("170945"))
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248357", format_time(remain)))
        -- self.ui.m_lblDes2:setString(getLang("52248357", format_time(remain)))
        notIn = self.canApplyTeam == 0
    elseif self.state == MAINSTATE.MATCHEND 
        or self.state == MAINSTATE.BATTLE then
        timeLeft = self.fightStartTime - now
        local remain = math.max(timeLeft, 0)
        self.ui.m_lblDes1:setString(getLang("52248356"))
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248357", format_time(remain)))
        -- self.ui.m_lblDes2:setString(getLang("52248357", format_time(remain)))
        notIn = self.canApplyTeam == 0
    elseif self.state == MAINSTATE.LIVE then
        if now < self.fightStartTime then
            local remain = math.max(self.fightStartTime - now, 0)
            self.ui.m_lblDes1:setString(getLang("52248358"))
            self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248357", format_time(remain)))
            -- self.ui.m_lblDes2:setString(getLang("52248357", format_time(remain)))
        elseif now >= self.fightStartTime then
            self.ui.m_lblDes1:setString(getLang("52248359"))
            self.ui.m_lblNode2:setVisible(false)
        end
        notIn = self.canApplyTeam == 0
    elseif self.state == MAINSTATE.PLAY then
        timeLeft = self.nextApplyTime - now
        local remain = math.max(timeLeft, 0)
        self.ui.m_lblDes1:setString(getLang("52248360"))
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248363", format_time(remain)))
        -- self.ui.m_lblDes2:setString(getLang("52248363", format_time(remain)))
        notIn = self.canApplyTeam == 0
    elseif self.state == MAINSTATE.REST then
        timeLeft = self.nextApplyTime - now
        local remain = math.max(timeLeft, 0)
        self.ui.m_lblDes1:setString("")
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), getLang("52248363", format_time(remain)))
        self.ctCtrl:createColorText(self.ui.m_lblDes3, cc.size(550, 0), "")
        self.ctCtrl:createColorText(self.ui.m_lblDes4, cc.size(550, 0), "")
        -- self.ui.m_lblDes2:setString(getLang("52248363", format_time(remain)))
        -- self.ui.m_lblDes3:setString("")
        self.ui.m_lblNode1:setVisible(false)
    end
    if timeLeft < 0 and timeLeft > -2 then
        self.ui.m_lblDes1:setString("")
        -- self.ui.m_lblDes2:setString("")
        self.ctCtrl:createColorText(self.ui.m_lblDes2, cc.size(450, 0), "")
        self.ui.m_lblNode1:setVisible(false)
        self.ui.m_lblNode2:setVisible(false)
        self:initMain()
    end
    if notIn then
        self.ui.m_lblDes1:setString(getLang("52248333"))
    end
    
end

function ConferenceTournamentEntranceView:onEnter()
	UIComponent:call("showPopupView", 1)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.marchForArena, TournamentKey)
    registerScriptObserver(self, self.addEnterAni, "MsgAddCTEnterAni")
end

function ConferenceTournamentEntranceView:onExit()
    postNotification("MsgUpdateCTRedPot")
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, TournamentKey)
    unregisterScriptObserver(self, "MsgAddCTEnterAni")
end

function ConferenceTournamentEntranceView:initMain()
    utils.requestServer('allianceTournament.getMainView', nil, nil, function ( tbl )
        -- dump( tbl, 'allianceTournament.getMainView,,,' , 10)
        self.ctCtrl:updateCTRedPotData(tbl)
        self:showDialogByState(tbl)
    end )
end

function ConferenceTournamentEntranceView:showDialogByState(tbl)
    self.state = atoi(tbl.state)
    self.applyNum = atoi(tbl.applyNum)
    self.applyEndTime = atoi(tbl.applyEndTime)/1000
    self.fightStartTime = atoi(tbl.fightStartTime)/1000
    self.nextApplyTime = atoi(tbl.nextApplyTime)/1000
    self.upLevel = tonumber(tbl.upLevel) or -1
    self.rank = tonumber(tbl.rank) or -1
    self.level = tonumber(tbl.level) or -1
    self.canApplyTeam = atoi(tbl.canApplyTeam)
    self.acceptNum = atoi(tbl.canApplyCount)
    self.mineState = atoi(tbl.mineState)
    self.isFirstWeek = atoi(tbl.isFirstWeek)
    self.shareNum = tonumber(tbl.shareNum or 0)--当前分享次数
    self.shareLimit = tonumber(tbl.shareLimit or 0)--分享次数上限
   
    if self.mineState == 1 then
        -- self.ui.m_btnSign:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSign, getLang("623903"))  
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSign, getLang("52248329")) 
        self.ui.m_btnSign:setEnabled(self.state == MAINSTATE.SIGN)
       
    end
    self.ui.m_btnShare:setVisible(self.shareLimit > 0 and self.state == MAINSTATE.SIGN)
    self:setRedPotStatus()

    if self.isFirstWeek == 1 then
        self.ui.m_sprRankOwn:setVisible(false)
        self.ui.m_nodeRank:setVisible(false)
        self.ui.m_btnSeasonDetail:setVisible(self.state < MAINSTATE.PLAY)
    else
        if self.level >0 then -- 上一轮有排名
            self.ui.m_sprRankOwn:setVisible(true)
            self.ui.m_nodeRank:setVisible(true)
            -- self.ui.m_lblDes3:setString(getLang("52248341", self.rank))
            self.ctCtrl:createColorText(self.ui.m_lblDes3, cc.size(550, 0), getLang("52248341", self.rank))
            self:showLevel()

            if self.upLevel == 0 then
                -- self.ui.m_lblDes4:setString(getLang("52248344"))
                self.ctCtrl:createColorText(self.ui.m_lblDes4, cc.size(550, 0), getLang("52248344"))
                self.ui.m_sprFlow:setVisible(false)
            elseif self.upLevel == 1 then
                self.ui.m_sprFlow:setVisible(true)
                -- self.ui.m_lblDes4:setString(getLang("52248342", self.level))
                self.ctCtrl:createColorText(self.ui.m_lblDes4, cc.size(550, 0), getLang("52248342", self.level))
            elseif self.upLevel == 2 then
                -- self.ui.m_lblDes4:setString(getLang("52248343", self.level))
                self.ctCtrl:createColorText(self.ui.m_lblDes4, cc.size(550, 0), getLang("52248343", self.level))
                self.ui.m_sprFlow:setVisible(true)
                self.ui.m_sprFlow:setFlipY(true)
            else
                self.ui.m_sprFlow:setVisible(false)
            end    
        end

        if self.rank == 0 then
            if self.canApplyTeam == 1 or self.applyNum >= self.acceptNum then
                -- self.ui.m_lblDes3:setString(getLang(""))
                self.ctCtrl:createColorText(self.ui.m_lblDes3, cc.size(550, 0), "")
            else
                -- self.ui.m_lblDes3:setString(getLang("52248413"))
                self.ctCtrl:createColorText(self.ui.m_lblDes3, cc.size(550, 0), getLang("52248413"))
            end
        end
    end

    if not table.isNilOrEmpty(tbl.seasonData) then
        self.seasonData = tbl.seasonData
        self.seasonData.curLevel = self.level
    end

    self:showSeasonDetail()

    self:onEnterFrame(0)
end

function ConferenceTournamentEntranceView:showLevel()
    local rank = self.level
    local rank3Tbl = {}
    if rank <= 1 then 
        table.insert(rank3Tbl, 3)
        table.insert(rank3Tbl, 2)
        table.insert(rank3Tbl, 1)
        self.ui.m_sprWoman:setPositionY(self.ui.m_sprRank3:getPositionY())
    elseif rank >= self.ctCtrl.maxAllianceLevel then
        table.insert(rank3Tbl, self.ctCtrl.maxAllianceLevel)
        table.insert(rank3Tbl, self.ctCtrl.maxAllianceLevel-1)
        table.insert(rank3Tbl, self.ctCtrl.maxAllianceLevel-2)
        self.ui.m_sprWoman:setPositionY(self.ui.m_sprRank1:getPositionY())
    elseif rank > 1 and rank < self.ctCtrl.maxAllianceLevel then
        table.insert(rank3Tbl, rank+1)
        table.insert(rank3Tbl, rank)
        table.insert(rank3Tbl, rank-1)
        self.ui.m_sprWoman:setPositionY(self.ui.m_sprRank2:getPositionY())
    end

    for k, v in ipairs(rank3Tbl) do
        local sf = CCLoadSprite:call("getSF", string.format("CTF_rank_%s.png", v))
        if sf then
            self.ui["m_sprRank" .. k]:setSpriteFrame(sf)
        end
    end

    rank = math.min(rank, self.ctCtrl.maxAllianceLevel)
    local sf = CCLoadSprite:call("getSF", string.format("CTF_rank_%s.png", rank))
    if sf then
        self.ui.m_sprRankOwn:setSpriteFrame(sf)
    end
end

function ConferenceTournamentEntranceView:setRedPotStatus()
    self.ui.m_sprRwPot1:setVisible(self.ctCtrl.redPotData ~= nil and self.ctCtrl.redPotData[1])
    self.ui.m_sprRwPot2:setVisible(self.ctCtrl.redPotData ~= nil and self.ctCtrl.redPotData[2])
end

function ConferenceTournamentEntranceView:marchForArena(param)
    if param then
        local  requestData = {
            {"dragonUid",CCString:create(param:valueForKey("petDragonUid"):getCString())},
            {"generalId",CCString:create(param:valueForKey("generalId"):getCString())},
            {"formationTrain",CCInteger:create(atoi(param:valueForKey("aormationId"):getCString()))},
            {"battleBookUuid",CCString:create(param:valueForKey("battleBookUuid"):getCString())},
            {"angelArmyId",CCString:create(param:valueForKey("angelArmyId"):getCString())},
            {"soldiers",param:objectForKey("soldiers")},
            {"dragonItemId", CCString:create(param:valueForKey("dragonItemId"):getCString())},
        }

        utils.requestServer('allianceTournament.requestArrange', requestData, nil, function ( tbl )
            -- dump( tbl, 'allianceTournament.requestArrange,,,' , 10)
            LuaController:flyHint("","",getLang("173350"))
            self.mineState = 1
            -- self.ui.m_btnSign:setEnabled(false)
            self.ui.m_sprRwPot1:setVisible(false)
            self.ctCtrl:updateCTRedPotData(nil, false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSign, getLang("623903"))  
            self.applyNum = self.applyNum + 1
            self.ui.m_lblDes1:setString(getLang("52248339", self.applyNum, self.acceptNum))
            if self.applyNum >= self.acceptNum then
                -- self.ui.m_lblDes3:setString(getLang(""))
                self.ctCtrl:createColorText(self.ui.m_lblDes3, cc.size(550, 0), "")
            end
        end )
	end
end

function ConferenceTournamentEntranceView:addParticle()
    self.ui.m_nodeAni1:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/xingguang.plist"
    local par = ParticleController:call("createParticleForLua", plistPath)
    par:setPosition(ccp(0, 0))
	self.ui.m_nodeAni1:addChild(par)

    self.ui.m_nodeAni2:removeAllChildren()
    local skin_file = table.concat({rootPath, "sk_ct_tx6_bg.atlas"})  
    local skin_json = table.concat({rootPath, "ct_tx6_bg.json"}) 
    if cc.FileUtils:getInstance():isFileExist(skin_file) and cc.FileUtils:getInstance():isFileExist(skin_json) then     
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setAnimation(0, "animation", true)
            self.ui.m_nodeAni2:addChild(animationObj)
            animationObj:setPosition(ccp(0, 0))
            animationObj:setScale(1.0)
        end
    end
end

function ConferenceTournamentEntranceView:setPetIcon()
    local baseId = self.ctCtrl.petId
    local icon = CCCommonUtilsForLua:getPropByIdGroup("night_pet", tostring(baseId), "icon")..".png"
    self.ui.m_sprPet:setSpriteFrame(utils.getSafeSpriteFrame(icon, "CTF_39.png"))
end

function ConferenceTournamentEntranceView:showSeasonDetail()
    local keyStr = string.format("ConferenceTournament_enterAni_%s", utils.getSelfUid())
    local hasOpen = cc.UserDefault:getInstance():getIntegerForKey(keyStr , 0)
    if not table.isNilOrEmpty(self.seasonData) 
    and keyStr == 0 then
        local view = Drequire("game.ConferenceTournament.ConferenceTournamentSeasonDetailView"):create(self.seasonData)
        PopupViewController:addPopupView(view)
    end
end

function ConferenceTournamentEntranceView:addEnterAni()
    local meltSpr = CCLoadSprite:call("createMeltSprite", "CTF_29.png", 2.5, 0.05, cc.vec3(255, 255, 255), cc.vec3(255, 193, 0))
    local winSize = getWinSize()
    if meltSpr then
        meltSpr:setPosition(cc.p(winSize.width / 2, winSize.height / 2))
        meltSpr:setScaleY(winSize.height/meltSpr:getContentSize().height)
        self:addChild(meltSpr, 1, 1)
    end
end

return ConferenceTournamentEntranceView
