
local FactionBaseView = Drequire("game.NewWorld.FactionBaseView")
local FactionKingdomView = class('FactionKingdomView',  FactionBaseView)
local FactionTaskCtrIns = Drequire("game.NewWorld.task.FactionTaskController").getInstance()

local ccud = cc.UserDefault:getInstance()

function FactionKingdomView:create(index)
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    CCLoadSprite:call("loadDynamicResourceByName", "CarnivalSkin_face")
    CCLoadSprite:call("loadDynamicResourceByName", "clash_weature")
    loadCommonResource(519, true) 
    local view = FactionKingdomView.new()
    if view:initView() then
        return view
    end
end

function FactionKingdomView:initView( index )
    LuaCmdController.getInstance().data = {}
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.ui:addForwardFuncs({"onClickSetMessage", "onClickSetSign", "onClickBelongNum","onBtnGotoMap","onButtonAdventure","onClickbuff","onButtonWeature"})
    if not self.m_ctrl:checkSessionOpen() then
        local c_s = self.ui.m_contentNode:getContentSize()
        self.ui.m_contentNode:setContentSize(cc.size(c_s.width, c_s.height + 60))
        self.ui.m_tabRootNode:setVisible(false)
        self.ui.m_contentNode1:setVisible(false)
        self.ui.m_contentNode:setVisible(true)
    end
    self:loadCCB("FactionKingdomView.ccbi")
    self:call("setViewSwallowTouch", true)
    self.m_isFirtEnter = true
    self:makeTaskRedDot()
    
    self:initBaseInfo()
    
    self.m_ctrl:reqKingdomBuff()
    self.m_ctrl:reqSerClashKingdomInfo()
    
    self:updateWeatherBtnState()
    self.isTriggerAdventure = false
    self.isTriggerWeature = false
    return true
end

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end


function FactionKingdomView:getInfoByCooperative(lang)
     return self.m_dataInfo.kingdomInfo.kingdomState == "3"  and  getLang("52248256")   or   lang
end 
    
    
function FactionKingdomView:isCooperative()
    return self.m_dataInfo.kingdomInfo.kingdomState == "3" 
end 


function FactionKingdomView:initBaseInfo()
    self.ui.m_influenceSign:setString(getLang("671977"))        -- 671977=总势力值：
    self.ui.m_selfKingdomSign:setString(getLang("52248123"))        -- 671977=总势力值：
    self.ui.m_clashStatusSign:setString(getLang("671972"))      -- 671972=王国状态：
    self.ui.m_kingMessageSign:setString(getLang("52248024"))
    self.ui.m_selfKingdomBuff:setString(getLang("52248267")) --buff

    adaptLabel(self.ui.m_belongNumSign, self.ui.m_belongNumLbl)
    adaptLabel(self.ui.m_influenceSign, self.ui.m_influenceLbl)
    adaptLabel(self.ui.m_selfKingdomSign, self.ui.m_selfKingdomLbl)
    adaptLabel(self.ui.m_clashStatusSign, self.ui.m_clashStatusLbl)
    adaptLabel(self.ui.m_selfKingdomBuff, self.ui.m_selfBuffLbl)

    self.ui.m_buttonSetting:setVisible(false)
    self.ui.m_titleTxt:setString(getLang("52248023"))
    self:setBtnVisible(5, false)
    self:setBtnVisible(6,CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_mall_open"))
    local curFactionState = self.m_ctrl:getFactionState()
    local openState = CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_potion")
    local treatmentBtnState = openState and (curFactionState == FACTION_STATE.FIGHTING_STATE or curFactionState == FACTION_STATE.AWARD_STATE)
    self:setBtnVisible(7,treatmentBtnState)
    local scienceBtnState = CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_science_open") and not treatmentBtnState
    self:setBtnVisible(4, scienceBtnState) --纷争科技开关
    if treatmentBtnState then
        local x,y = self.ui.m_baseNode4:getPosition()
        self.ui.m_baseNode6:setPosition(ccp(x,y))
    end
end

function FactionKingdomView:FactionFlagUpdate()
    
    local isAllView = false 
    local  banners =   self.m_ctrl.m_frogsArr

    if not banners then  
        self.ui.m_FlagRed:setVisible(false)
        return 
    end 
    for  _,v in pairs(banners) do 
       
        if v.state == "1" then 
            local  savekey = "FactionKFlags_"..utils.getSelfUid().."_"..v.bannerId
            local  isView = ccud:getBoolForKey(savekey,true)
            if   isView then 

                isAllView  =   true 
                break
            end 
        end 
    end 
    
    self.ui.m_FlagRed:setVisible(isAllView)

end 
function FactionKingdomView:FactionAdventureTask_update(tbl)
    if  tbl.taskArr  then 

  
      self.AdventureConfig = tbl.taskArr[1]
      

      local curTurn = self.m_ctrl:getWeatherTurn()
      local lastTrun = ccud:getIntegerForKey("ShowWeather_Turn")
      if curTurn and lastTrun and tonumber(curTurn) == lastTrun and self:checkTblRet() then
          self.isTriggerWeature = true
      end
      
      self.ui.m_pNodeAdventure:setVisible(true)
      if  not self:getAdventureDB()  then 
          self.ui.m_pNodeAdventure:setVisible(false)
          if self.isTriggerWeature then
              self:onButtonAdventure()
          else
              self.isTriggerAdventure = true
          end
      end 
    end 
end 

function FactionKingdomView:getAdventureDB()
 
     local savekey = "Adventure_"..utils.getSelfUid().."_".. self.AdventureConfig.id 
      
     local  isView =  ccud:getBoolForKey(savekey,false)

     return isView
     
end 

function FactionKingdomView:onEnter( ... )
    if self.m_isFirtEnter then
        self.m_isFirtEnter = false
    else
        self:updateTimer()
    end

   -- self.m_ctrl:reqKingdomBuff()
    FactionTaskCtrIns:reqData(function()
        local _ = self.updateTaskRedDot and self:updateTaskRedDot()
    end)
    gNotifierCenter:listen(self.m_ctrl.m_refreshClashDataKey, self.onGetDataBack, self)
    gNotifierCenter:listen("FactionFlag_update", self.FactionFlagUpdate, self) 
    gNotifierCenter:listen("FactionAdventureTask_update", self.FactionAdventureTask_update, self) 
    gNotifierCenter:listen("closeAdventureView", self.closeAdventureView, self) 
    gNotifierCenter:listen("closeWeatureView", self.closeWeatherView, self)
    gNotifierCenter:listen("showAdventure_after_weature", self.showAdventureAfterWeature, self)
    gNotifierCenter:listen("MSG_CHANGE_UI", self.changeUI, self)
    registerScriptObserver(self, self.updateData, "FactionKingdomTech_Get_Data")
    self.m_ctrl:reqKingdomAvatarData()

    --self:checkTriggerWeature()
end

function FactionKingdomView:checkTriggerWeature()
    if not self.m_ctrl then
        self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    end
    if self:checkIsWeatherShow() and self.m_ctrl:checkShowStateView() then
        self:onButtonWeature()
    else
        self.isTriggerWeature = true
    end
end

function FactionKingdomView:updateWeatherBtnState()
    local weatherId = self.m_ctrl:getWeatherId()
    local weatherTurn = self.m_ctrl:getWeatherTurn()

    local lastTurn = ccud:getIntegerForKey("ShowWeather_Turn")
    if weatherTurn and weatherId and lastTurn == tonumber(weatherTurn) then
        self.ui.m_pNodeWeature:setVisible(true)
    else
        self.ui.m_pNodeWeature:setVisible(false)
    end
    if tonumber(lastTurn) == 0 then
        self.ui.m_pNodeWeature:setVisible(false)
    end
    if not self:checkTblRet() and self.ui.m_pNodeWeature:isVisible() then
        self.ui.m_pNodeWeature:setVisible(false)
    end
end

function FactionKingdomView:onExit( ... )
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    gNotifierCenter:ignore(self.m_ctrl.m_refreshClashDataKey, self.onGetDataBack, self)
    gNotifierCenter:ignore("FactionFlag_update", self.FactionFlagUpdate, self)
    gNotifierCenter:ignore("FactionAdventureTask_update", self.FactionAdventureTask_update, self)
    gNotifierCenter:ignore("closeAdventureView", self.closeAdventureView, self) 
    gNotifierCenter:ignore("closeWeatureView", self.closeWeatherView, self)
    gNotifierCenter:ignore("showAdventure_after_weature", self.showAdventureAfterWeature, self)
    gNotifierCenter:ignore("showAdventure_after_weature", self.changeUI, self)
    self.m_ctrl:reqKingdomBuff()
end

function FactionKingdomView:onCleanup()
	gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "FactionKingdomTech_Get_Data")
end

function FactionKingdomView:closeAdventureView()
    -- if self.adventureView then 
    --     self.adventureView:removeFromParent()
    --     self.adventureView = nil 
    -- end
     

    local savekey = "Adventure_"..utils.getSelfUid().."_".. self.AdventureConfig.id 
      
    ccud:setBoolForKey(savekey,true)
    ccud:flush()


    local pic = CCLoadSprite:createSprite("clash_faction_gantanhao_liang.png")

    self.ui.rootLayer:addChild(pic)
    pic:setZOrder(99999)
    local realSize = getWinSize()

    local  posStarx, posStary=  self.ui.m_pNodeStar:getPosition()
    local pos = ccp(posStarx,posStary)
    pic:setPosition(pos)
    
    local endx,endy =  self.ui.m_pNodeAdventure:getPosition()
    
    local moveto = cc.MoveTo:create(0.3, cc.p(endx, endy))

    pic:runAction(cc.Sequence:create(cc.DelayTime:create(0.5),moveto, cc.CallFunc:create(function ()
        self.ui.m_pNodeAdventure:setVisible(true)
        pic:removeFromParent()

    end), cc.RemoveSelf:create()))
   
end 

function FactionKingdomView:closeWeatherView()
    local pic = CCLoadSprite:createSprite("icon-01.png")
    self.ui.rootLayer:addChild(pic)
    pic:setZOrder(99999)
    local realSize = getWinSize()

    local  posStarx, posStary=  self.ui.m_pNodeStar:getPosition()
    local pos = ccp(posStarx,posStary)
    pic:setPosition(pos)
    
    local endx,endy =  self.ui.m_pNodeWeature:getPosition()
    
    local moveto = cc.MoveTo:create(0.3, cc.p(endx, endy))

    pic:runAction(cc.Sequence:create(cc.DelayTime:create(0.5),moveto, cc.CallFunc:create(function ()
        self.ui.m_pNodeWeature:setVisible(true)
        self.isTriggerWeature = true
        pic:removeFromParent()
        if self.isTriggerAdventure then
            gNotifierCenter:trigger("showAdventure_after_weature")
        end
    end), cc.RemoveSelf:create()))
end

function FactionKingdomView:onGetDataBack(data)
    local data = self.m_ctrl:getFactionKingdomInfoData()
    self.m_dataInfo = data
    self:refreshKingdomInfo()
end

function FactionKingdomView:onClickBtn1( ... )
    self.m_ctrl:showServerRankView()
end

function FactionKingdomView:onClickBtn2( ... )
    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.MATCHING_STATE
        or curFactionState == FACTION_STATE.ANNOUNCING_STATE
        or curFactionState == FACTION_STATE.WAITING_STATE
        then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248000"))
            return 
    end
    if curFactionState == FACTION_STATE.FINAL_RANK_STATE or
    curFactionState == FACTION_STATE.FINAL_AWARD_STATE then 
        -- 52248166=纷争已经结束
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248166"))
        return
    end
    local view = Drequire("game.NewWorld.rank.FactionPlayerRankView").create(self.m_ctrl.factionNum)
    PopupViewController:addPopupInView(view)
end

function FactionKingdomView:onClickBtn3( ... )
    self.m_ctrl:showTaskView()
end

function FactionKingdomView:onClickBtn4( ... )
    local curFactionState = self.m_ctrl:getFactionState()
    if curFactionState == FACTION_STATE.CLOSE_STATE then --关闭阶段不可进入不可升级
        LuaController:flyHint("", "", getLang("52248161"))
        return 
    end
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == -1 then
        local view = Drequire("game.NewWorld.tech.FactionKingdomTechView").create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("52248162"))
    end
end

function FactionKingdomView:onClickBtn5( ... )
    self.m_ctrl:showDetailView()
end

function FactionKingdomView:onClickBtn6( ... )
    self.m_ctrl:showStoreView()
end

function FactionKingdomView:onClickBtn7( ... )
    self.m_ctrl:showTreatmentView()
end

--getInfoByCooperative
function FactionKingdomView:refreshKingdomInfo()
    local kingdomInfo = self.m_dataInfo.kingdomInfo
    local curTurn = kingdomInfo.curTurn
    local id = kingdomInfo.fortuneId
    local turn = kingdomInfo.fortuneTurn
    if not id or not turn or tonumber(turn) ~= tonumber(curTurn) then
        self.ui.m_pNodeWeature:setVisible(false)
    end

    self.ui.m_titleLbl:setString(kingdomInfo.kingdomName)
    self.ui.m_influenceLbl:setString(  self:getInfoByCooperative(kingdomInfo.kingdomScore) )
    self.ui.m_selfKingdomLbl:setString( self:getInfoByCooperative(kingdomInfo.selfScore) )
    self.ui.m_clashStatusLbl:setString(getLang(self.m_ctrl:getClashStateName(kingdomInfo.kingdomState)))
    

    local perentBuff =  self.m_ctrl:getKingdomBuff(kingdomInfo.serverId)

    self.ui.m_selfBuffLbl:setString(perentBuff)

   
    local strPic =   self.m_ctrl:getFlagSpriteName(kingdomInfo.avatar)
   
	self.ui.m_iconSpr:setSpriteFrame(CCLoadSprite:call("loadResource", strPic))
    
    if  kingdomInfo.kingdomState == "1" then 
         local   spr  = utils.getSafeSprite("NewWorld_Flags_FS.png", "NewWorld_Flags_FS.png")

         if spr then 
            self.ui.m_iconNode:addChild(spr)
            spr:setPosition(ccp(-10,56))
         end 
    end 
    

    local belongKingCnt = 0 
    if not table.isNilOrEmpty(kingdomInfo.belongKingdom) then
        belongKingCnt = #kingdomInfo.belongKingdom - 1
    end
    self.ui.m_belongNumNode:setVisible(belongKingCnt > 0)
    -- 671946=所属势力：
    if kingdomInfo.kingdomState ~= "1" then     -- 主国
        local kingdomInfo = self.m_dataInfo.kingdomInfo
        self.ui.m_belongNumSign:setString(getLang("671976"))        -- 671976=附属国数量：
        if belongKingCnt > 0 then
            self.ui.m_belongNumLbl:setString(belongKingCnt)
        else
            self.ui.m_belongNumLbl:setString(getLang("110077"))
        end

        -- if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID then
        --     self.ui.m_buttonAvatar:setVisible(false)
        -- else
        --     self.ui.m_buttonAvatar:setVisible(true)
        --     self.ui.m_buttonAvatar:setPositionX(0)
        -- end
    else        -- 附属国
        self.ui.m_belongNumSign:setString(getLang("671946"))
        if string.isNilOrEmpty(kingdomInfo.leaderKingdom) then
            self.ui.m_belongNumLbl:setString(getLang("110077"))
        else
            self.ui.m_belongNumLbl:setString(kingdomInfo.leaderKingdom)
        end
        --self.ui.m_buttonAvatar:setVisible(false)
    end
    adaptLabel(self.ui.m_belongNumSign, self.ui.m_belongNumLbl)

    local turnStr = string.join("", tostring(self.m_ctrl.factionCurTurn), "/", tostring(self.m_ctrl.factionMaxTurn))
    self.ui.m_kingMessageLbl:setString(turnStr)
    adaptLabel(self.ui.m_kingMessageSign, self.ui.m_kingMessageLbl)

    self:updateTimer()
    if  CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_server_task") then 

        local curFactionState = self.m_ctrl:getFactionState() 
        if curFactionState ~=  FACTION_STATE.CLOSE_STATE 
            and curFactionState ~=  FACTION_STATE.WAITING_STATE
            and curFactionState ~=  FACTION_STATE.FINAL_RANK_STATE
            and curFactionState ~=  FACTION_STATE.FINAL_AWARD_STATE then 
            self.m_ctrl:reqAdventureTaskData()
        end 

    end 
end

function FactionKingdomView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end

    if table.isNilOrEmpty(self.m_dataInfo) then
        return
    end

    self.ui.m_kingdomInfoNode:removeAllChildren()
    local kingdomInfo = self.m_dataInfo.kingdomInfo
    local curFactionState = self.m_ctrl:getFactionState()
    local stepName = self.m_ctrl:getClashStepsName(curFactionState)
    self.ui.m_stateInfoLbl:setString(stepName)
    local leftTimeTxt = "671980"
    if curFactionState == FACTION_STATE.WAITING_STATE then          -- 准备阶段
        self.ui.m_stateInfoTip:setString(getLang("672007"))
        leftTimeTxt = "672008"
        self:setEndingInfo()
    elseif curFactionState == FACTION_STATE.MATCHING_STATE then     -- 宣战阶段
        if kingdomInfo.kingdomState ~= "1" then
            -- 不为附属国
            -- 671978=纷争战场处于宣战状态，本势力可对相邻王国进行宣战。
            self.ui.m_stateInfoTip:setString(getLang("671978"))
            if  self:isCooperative() then 
                self:setWaitingForCooperation()
            else 
                self:setDeclareInfo()
            end 
            
        elseif kingdomInfo.kingdomState == "1" then  -- 附属国不可能处于合服装题啊
            -- 671979=纷争战场处于宣战状态，本势力可决定臣服或起义。
            self.ui.m_stateInfoTip:setString(getLang("671979"))
            self:setDependencyInfo()
        end
    elseif curFactionState == FACTION_STATE.ANNOUNCING_STATE then   -- 公示阶段
        -- 671996=所有势力均已结束宣战，请国王及指挥官们确认攻守目标，尽早安排战术！
        self.ui.m_stateInfoTip:setString(getLang("671996"))

        if  self:isCooperative() then 

            self:setWaitingForCooperation()
        else 
            self:setPublicityInfo()
        end 

        
        leftTimeTxt = "671997"
    elseif curFactionState == FACTION_STATE.FIGHTING_STATE then     -- 纷争阶段
        -- 672000=战争开始了，良好的沟通往往是胜利的关键要素之一，祝各位领主好运~
        self.ui.m_stateInfoTip:setString(getLang("672000"))
        self:setWaringInfo()
        leftTimeTxt = "52248019"
        self:setBtnVisible(5, true)
    elseif curFactionState == FACTION_STATE.AWARD_STATE then        -- 结算
        -- 672005=正在清理各王国战场，请在邮件中查收个人排行奖励。\n结算阶段结束时，各王国的归属权会进行变动。
        self.ui.m_stateInfoTip:setString(getLang("672005"))
        self.ui.m_stateInfoTime:setPositionY(-100)
        leftTimeTxt = "672006"
        self:setAwardInfo()
    elseif curFactionState == FACTION_STATE.FINAL_RANK_STATE then   -- 冲刺
        -- 52248076=经过激烈的竞争，本赛季势力归属已经定型，但是各位领主依旧可以通过研究纷争科技获得势力值，让自己的实力和王国获得更好的奖励。
        self.ui.m_stateInfoTip:setString(getLang("52248076"))
        leftTimeTxt = "52248074"
        self:setEndingInfo()
    elseif curFactionState == FACTION_STATE.FINAL_AWARD_STATE then  -- 兑换
        -- 52248077=经过激烈的竞争，纷争战场已经告一段落，各位领主可以尽情的享受胜利果实。
        self.ui.m_stateInfoTip:setString(getLang("52248077"))
        leftTimeTxt = "52248075"
        self:setEndingInfo()
    elseif curFactionState == FACTION_STATE.CLOSE_STATE then  -- 关闭
        self.ui.m_stateInfoTip:setString('')
        leftTimeTxt = ""
    end

    if string.isNilOrEmpty(leftTimeTxt) then
        self.ui.m_stateInfoTime:removeAllChildren()
    else
        local endTime = tonumber(self.m_dataInfo.endTime or 0) / 1000
        self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
            if last > 0 then
                if not tolua.isnull(self) and self.ui then
                    self.ui.m_stateInfoTime:removeAllChildren()
                    local txt = string.join('', '<s 16><c DAA656FF>', getLang(leftTimeTxt), '<s 16><c FA090EFF>', CC_SECTOA(last))
                    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(600,0), true, false)
                    contentLabel:setAnchorPoint(ccp(0.5, 0.5))
                    self.ui.m_stateInfoTime:addChild(contentLabel)
                end
            elseif not self.m_hadReqOnce then
                self:runAction(utils.getDelayAction( 2, function (  )
                    self.m_ctrl:reqSerClashKingdomInfo()
                end ))
                self.m_hadReqOnce = true
            end
        end)
    end
end

function FactionKingdomView:onClickSetMessage( ... )
end

function FactionKingdomView:onClickSetSign( ... ) --FactionKingdomSelectAvatarView 这里暂时启用，使用新的

    if isCrossServerNow() then
        -- 137705=您当前处于跨服状态，无法使用该功能。
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
        return
    end

    local view = Drequire("game.NewWorld.FactionFlagView"):create(self.m_dataInfo)
    PopupViewController:addPopupView(view)
end

function FactionKingdomView:onClickBelongNum( ... )
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomBelongView"):create(self.m_dataInfo)
    PopupViewController:call("addPopupView", view)
end
function FactionKingdomView:onClickbuff( ... )
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomBuffExplainView"):create(self.m_dataInfo)
    PopupViewController:call("addPopupView", view)
end

function FactionKingdomView:setDeclareInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDeclareView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end

function FactionKingdomView:setWaitingForCooperation() --待合服状态
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomCooperationView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end


function FactionKingdomView:setDependencyInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    -- -- if CCCommonUtilsForLua:isFunOpenByKey("---") then
        local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDonate"):create(viewSize)
        self.ui.m_kingdomInfoNode:addChild(view)
    -- else
    --     local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomDependencyView"):create(self.m_dataInfo, viewSize)
    --     self.ui.m_kingdomInfoNode:addChild(view)
    -- end
end

function FactionKingdomView:setPublicityInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomPublicityView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end

function FactionKingdomView:setWaringInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomWaringView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end

function FactionKingdomView:setEndingInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomEndingView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end

function FactionKingdomView:setAwardInfo()
    local viewSize = self.ui.m_kingdomInfoNode:getContentSize()
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomAwardView"):create(self.m_dataInfo, viewSize)
    self.ui.m_kingdomInfoNode:addChild(view)
end

function FactionKingdomView:showAdventureAfterWeature()
    self:onButtonAdventure()
end

function FactionKingdomView:onButtonAdventure()
    -- 传入网络数据 
    if  self.AdventureConfig then
     
        local config = self.m_ctrl:getAdventureConfigs()[tostring(self.AdventureConfig.id)]

        if config then
            self.AdventureConfig.config = config
          
            self.adventureView = Drequire("game.NewWorld.FactionAdventureTaskView"):create(self.AdventureConfig)
           -- self:addChild(self.adventureView)
            PopupViewController:addPopupView(self.adventureView)
        end 
     
    end
end 

function FactionKingdomView:checkIsWeatherShow()
    local curTurn = self.m_ctrl:getWeatherTurn()
    local lastTrun = ccud:getIntegerForKey("ShowWeather_Turn")
    local turn = self.m_ctrl.factionCurTurn
    if curTurn and tonumber(curTurn) ~= lastTrun and self:checkTblRet() then
        return true
    end
    return false
end

function FactionKingdomView:makeTaskRedDot()
	if self.m_redDotNode then
		return
	end

	self.m_redDotNode = cc.Node:create()
    local taskBtnX = self.ui.m_baseNode3:getPositionX()
	self.m_redDotNode:setPosition(cc.p(taskBtnX + 25, 95))
	self.ui.m_bottomNode:addChild(self.m_redDotNode)

	local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
	redDotSprite:setScale(0.5)
	self.m_redDotNode:addChild(redDotSprite)

	self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0, 0))
	self.m_redDotNode:addChild(self.m_redDotLabel)

	self.m_redDotNode:setVisible(false)
end

function FactionKingdomView:updateTaskRedDot()
    local tasksData = FactionTaskCtrIns:getTaskData()
    local info = table.find(tasksData.taskArr, function(cur)
        local state = tonumber(cur.state)
        local process = tonumber(cur.process)
        local targetNum = tonumber(cur.targetNum)
        return state == 0 and process >= targetNum
    end)
    self.m_redDotNode:setVisible(not table.isNilOrEmpty(info))
end

function FactionKingdomView:updateData()
    self.m_ctrl:reqSerClashKingdomInfo()
end

function FactionKingdomView:onBtnGotoMap()
    LogController:sendBiEvent("FactionViewGoto_ClickEvent")
    PopupViewController:call("removeAllPopupView")
    require("game.NewWorld.NewWorldMapMgr"):getInstance():showNewWorld(2)
end

function FactionKingdomView:checkTblRet()
    local id = self.m_ctrl:getWeatherId()
    local open = false
    local tb = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_fortune")
    for k, v in pairs(tb) do
        if v.id == id then
            open = true
            break
        end
    end
    return open
end

function FactionKingdomView:onButtonWeature()
    local id = self.m_ctrl:getWeatherId()
    local view = Drequire("game.NewWorld.FactionWeatureView"):create(self.m_ctrl:getWeatherId())
    PopupViewController:addPopupView(view)
end

function FactionKingdomView:changeUI()
    if self:checkIsWeatherShow() then
        self:onButtonWeature()
    end
end

return FactionKingdomView