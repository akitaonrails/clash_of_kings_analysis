--纷争总览
local FactionOverviewLayer = class('FactionOverviewLayer', cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local ReqActTag = 1
function FactionOverviewLayer:ctor(viewSize, firstTimeMark)
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OptionalLibao_face")
    CCLoadSprite:call("doResourceByGeneralIndex", 2, true)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionOverviewLayer.ccbi", 0, viewSize,true,{
        'onBtnRank','onBtnGiveRwd','onBtnKingRwd','onBtnPre','onBtnNext', 'onClickFabulous','onClickGoList'
    })
    self:initView(firstTimeMark)
end

function FactionOverviewLayer:initView(firstTimeMark)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.m_gl_ctrl = require("game.NewWorld.like.GiveLikeController").getInstance()
	gNotifierCenter:listen(self.m_ctrl.m_refreshPresentInfoKey, self.refreshView, self)
    gNotifierCenter:listen(self.m_ctrl.m_refreshClashKingRewardKey, self.refreshKingGetReward, self)
    gNotifierCenter:listen(self.m_gl_ctrl.faction_givelike_main, self.refreshGivelikeMain, self)
    gNotifierCenter:listen(self.m_gl_ctrl.faction_givelike_fabulous, self.parseGivelikeFabulous, self)

  

    local data = self.m_ctrl:getFactionKingdomInfoData()
    self.m_kingRwdId =  self.m_ctrl:getSelfServerData(data.kingdomInfo.groupId,"k1")
    self.rewardConfig =   self.m_ctrl:getSelfServerConfig(data.kingdomInfo.groupId)
    
    self.isView =  self.rewardConfig ~= nil 
    if not self.rewardConfig then 
        self.rewardConfig = {}
        self.rewardConfig.id = data.kingdomInfo.groupId
    end 
    self.m_dataInfo = data
    self.m_rwdListNodeSize = self.ui.m_rwdList1:getContentSize()
    self:getTouchBoxEv():add(self.onBoxIconTouch,self)
    self:initStaticTxt()
    self:initTableView()
    self:refreshKingRewardShow()
    self:initGiveAndRankRwd(self.ui.m_rwdList2, 'k5',data.kingdomInfo.groupId)
    self:initGiveAndRankRwd(self.ui.m_rwdList3, 'k6',data.kingdomInfo.groupId)
    self:initAnimAndParNode( firstTimeMark )
    

        if table.isNilOrEmpty(self.m_ctrl:getPresentInfo(self.rewardConfig.id )) then
            self.m_ctrl:reqPresentInfo(self.rewardConfig.id)
        end

   
    self.m_curFactionState = self.m_ctrl:getFactionState()
    self:refreshTurnView()
    self:refreshView()
    
    if CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_group") then 
        if  self.isView then 
            self:initAearNode()
        end 
    end 

    
end

function FactionOverviewLayer:initAearNode(  )
    local pamars  = {}
    pamars.groupId = self.m_dataInfo.kingdomInfo.groupId
    pamars.size  = ccp(144,32)
    self.mWarzoneView = Drequire("game.NewWorld.FactionWarzoneNode"):create(pamars)
    self.ui.m_pNodeAear:addChild(self.mWarzoneView)

    self.mWarzoneView:setChangeSelectFunc(function(config)

        self:updateRewardByConfig(config)
    
    end )
end 

function FactionOverviewLayer:updateRewardByConfig(config)

    self.m_kingRwdId = config["k1"]
    self:refreshKingRewardShow()
    
    self:updateGiveAndRankRwd(self.ui.m_rwdList2, 'k5',config)
    self:updateGiveAndRankRwd(self.ui.m_rwdList3, 'k6',config)
    self.rewardConfig = config

    if table.isNilOrEmpty(self.m_ctrl:getPresentInfo(self.rewardConfig.id)) then
        self.m_ctrl:reqPresentInfo(self.rewardConfig.id)
    else 
        self:refreshView()
    end
     
  
    self.ui.m_kingRwdTxt:setString( tostring(self.rewardConfig.id)  == tostring(self.m_ctrl.mainGroup) and   getLang('52248103')  or  getLang('52248273'))
    
    --
end 


--特殊特效动画在这里添加
function FactionOverviewLayer:initAnimAndParNode( firstTimeMark )
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode1:addChild(particle1)
            self.ui.m_parNode1:setVisible(false)
        end
        local particle2 = ParticleController:call("createParticle", resName)
        if particle2 then
            self.ui.m_parNode2:addChild(particle2)
            self.ui.m_parNode2:setVisible(false)
        end
    end
    if firstTimeMark then
        for idx = 1, 3 do
            local nodeName = self.ui['m_parClickNode'..idx]
            local particleNode = cc.Node:create()
            local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
            PaticleEff:setScale(0.6)
            nodeName:addChild(PaticleEff)
            local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
            PaticleEff2:setScale(0.6)
            particleNode:addChild(PaticleEff2)
            nodeName:addChild(particleNode)
        end
    end
end

function FactionOverviewLayer:refreshKingGetReward()
    self.ui.m_parNode1:setVisible(not self.m_ctrl:checkHadGetReward())
end

function FactionOverviewLayer:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleLbl, getLang('52248102')},
        {self.ui.m_titleLbl2, getLang('52248106')},
        {self.ui.m_kingRwdTxt, getLang('52248103')},
        {self.ui.m_giveTxt, getLang('52248104')},
        {self.ui.m_rankTxt, getLang('52248105')},
        {self.ui.m_kingListDes, getLang('52248119')},
        {self.ui.m_numCount, 'x0'},
        {self.ui.m_curTurnDes, getLang('500118') .. ':'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    if  self.rewardConfig and tostring(self.rewardConfig.id)  ~= tostring(self.m_ctrl.mainGroup)  then 
        self.ui.m_kingRwdTxt:setString( getLang('52248273'))
    end 
    
end

function FactionOverviewLayer:refreshTurnView()
    local data = self.m_ctrl:getOverviewXmlData()
    local curFactionState = self.m_curFactionState
    local curTurn = self.m_ctrl.factionCurTurn
    local maxTurn = self.m_ctrl.factionMaxTurn
    self.m_overviewData = data
    self.m_curTurn = curTurn
    self.m_maxTurn = maxTurn

    local turnData
    if self.m_selecTurn then
        turnData = data[self.m_selecTurn]
    else
        self.m_selecTurn = curTurn
        turnData = data[curTurn]
        if self.m_ctrl:checkCurIsMaxTurn() then
            if curFactionState > FACTION_STATE.AWARD_STATE then
                turnData = data[curTurn + 1]
                self.m_selecTurn = curTurn + 1
                self.m_endState = true
            end
        end
    end

    if turnData then
        local showTurn = self.m_selecTurn > maxTurn and maxTurn or self.m_selecTurn
        self.ui.m_curTurnTxt:setString(showTurn .. '/' .. maxTurn)
        local turnDay = string.split(turnData.turn_day,';')
        local cellData = {}
        for _,v in ipairs(turnDay) do
            table.insert(cellData, {
                dayInfo = v,
                selectTurn = self.m_selecTurn
            })
        end
        self:setTableViewDataSource("m_listView", cellData)
    end

    self.ui.m_preNode:setVisible(self.m_selecTurn ~= 1)
    self.ui.m_nextNode:setVisible(self.m_selecTurn <= maxTurn)
end

function FactionOverviewLayer:refreshView()
    local curFactionState = self.m_curFactionState
    if curFactionState == FACTION_STATE.FINAL_AWARD_STATE then 
        self.ui.m_kingNode:setVisible(true)
        self.ui.m_bannerNode:setVisible(false)
        if self.m_ctrl:isFactionKingInAwardState(self.rewardConfig.id) then
            if not self.m_hadInitCheck then
                self.m_hadInitCheck = true
                self.m_ctrl:reqClashKingRewardCheck()
            end
            self.ui.m_parNode2:setVisible(self.m_ctrl:checkCanGiveReward(self.rewardConfig.id))
        end
    else
        self.ui.m_kingNode:setVisible(false)
        self.ui.m_bannerNode:setVisible(true)
        if not self.m_hadInit then
            self.m_hadInit = true
            local bannerData = self.m_ctrl:getXmlBannerData()
            self.ui.m_btnNode:setVisible(false)
            if not table.isNilOrEmpty(bannerData) then
                self.m_bannerData = bannerData
                self.m_recordCount = #self.m_bannerData
                -- self.ui.m_btnNode:setVisible(true)
                self:addDownScrollToNode()
                -- self:addChangePointTag()
                -- self:initBtnEvent()
    
                local function move()
                    self.m_autoMove = true
                    self:touchMoveCell(1)
                end
                local bannerMoveStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","faction_overview",'k8')
                local bannerMoveTime = string.isNilOrEmpty(bannerMoveStr) and 2 or tonumber(bannerMoveStr)
                local delayAction = cc.DelayTime:create(bannerMoveTime)
                local seq = cc.Sequence:create(delayAction, cc.CallFunc:create(move))
                local moveForever = cc.RepeatForever:create(seq)
                moveForever:setTag(ReqActTag)
                self:runAction(moveForever)
    
                if self.m_tableViewList then
                    self:refreshTableView()
                end
            end
        end
    end
end

function FactionOverviewLayer:onBoxIconTouch(touchNode)
    if not touchNode then
        return
    end
    local inner = self.m_boxScrollView:getContainer()
    if not inner then
        return
    end
    local all_chs = inner:getChildren()
    if table.isNilOrEmpty(all_chs) then
        return
    end
    local pa = touchNode:getParent()
    if not pa then
        return
    end

    local find_idx = table.findVar(all_chs,pa)
    if not find_idx then
        return
    end

    local rwdData = self.m_ctrl:getRwardDataByIdx(find_idx,self.rewardConfig.id)
    if rwdData then
        local param = {
            rewardId = rwdData.rewardId,
            boxItemId = self.m_ctrl:getBoxGoodsId(find_idx,self.rewardConfig.id),
            groupId  = self.rewardConfig.id,
        }
        local view = Drequire("game.NewWorld.overview.FactionGiveRewardShow"):create(param)
        PopupViewController:addPopupView(view)
    end
end

function FactionOverviewLayer:updateGiveAndRankRwd(pNode, configIdx,config)

    local goodsStr = config[configIdx]
    if string.isNilOrEmpty(goodsStr) then
        return
    end
    local goodsTbl = string.split(goodsStr,';')
    local data = {}
    for _,v in ipairs(goodsTbl) do
        table.insert(data, {
            type = RewardTypeConfig.R_GOODS,
            value = {
                itemId = v,
            }
        })
    end
    local otherParams = configIdx == 'k5' and {notShowBoxDetail = true} or nil
    local sc = self:createRwdIcons(data, pNode, self.m_rwdListNodeSize,otherParams)
    if configIdx == 'k5' then
        self.m_boxScrollView = sc
        self.m_boxGoodsTbl = goodsTbl
    end

end 
 
function FactionOverviewLayer:initGiveAndRankRwd(pNode, configIdx,groupId)
    local goodsStr = self.m_ctrl:getSelfServerData(groupId,configIdx)
    if string.isNilOrEmpty(goodsStr) then
        return
    end
    local goodsTbl = string.split(goodsStr,';')
    local data = {}
    for _,v in ipairs(goodsTbl) do
        table.insert(data, {
            type = RewardTypeConfig.R_GOODS,
            value = {
                itemId = v,
            }
        })
    end
    local otherParams = configIdx == 'k5' and {notShowBoxDetail = true} or nil
    local sc = self:createRwdIcons(data, pNode, self.m_rwdListNodeSize,otherParams)
    if configIdx == 'k5' then
        self.m_boxScrollView = sc
        self.m_boxGoodsTbl = goodsTbl
    end
end

function FactionOverviewLayer:refreshKingRewardShow()
    if string.isNilOrEmpty(self.m_kingRwdId) then
        return
    end
    local rwd = GlobalData:call("getCachedRewardData", self.m_kingRwdId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        GlobalData:call("requestRewardData", self.m_kingRwdId)
        return
    end
    self:createRwdIcons(rwdData, self.ui.m_rwdList1, self.m_rwdListNodeSize)
end

function FactionOverviewLayer:createRwdIcons(rwdData, rootNode, nodeOriSize, otherParams)
	local iconWidth = 60
	local iconCellWidth = 80
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
    local ev = self:getTouchBoxEv()
	local rwdScrollView = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),16} , 6},ev,otherParams)
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdScrollView)
    return rwdScrollView
end

function FactionOverviewLayer:onEnter( ... )
    registerScriptObserver(self, self.refreshKingRewardShow, "MSG_GET_REWARD_DETAIL_BACK")
    self:updateTimer()
    if self.m_curFactionState == FACTION_STATE.FINAL_AWARD_STATE then 
        if self.m_gl_ctrl:getPresentMain() then
            self.m_gl_ctrl:reqPresentMain()
        end
    end
end

function FactionOverviewLayer:onExit( ... )
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    
  
end

function FactionOverviewLayer:onCleanup()
	gNotifierCenter:ignoreScope(self)
    self:getTouchBoxEv():remove(self.onBoxIconTouch,self)
end

function FactionOverviewLayer:onBtnRank()
    self.ui.m_parClickNode3:setVisible(false)
    self.m_ctrl:showServerRankView(self.rewardConfig)
end

function FactionOverviewLayer:onBtnGiveRwd()
    self.ui.m_parClickNode2:setVisible(false)
    self.m_ctrl:showGiveRewardView(self.rewardConfig)
end

function FactionOverviewLayer:onBtnKingRwd()
    self.ui.m_parClickNode1:setVisible(false)
    self.m_ctrl:showKingRewardView(self.rewardConfig)
end

function FactionOverviewLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.NewWorld.overview.FactionOverviewCell", 
    cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
    5, "FactionOverviewCell")
    self.ui.m_listView:setTouchEnabled(false)
end

function FactionOverviewLayer:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionOverviewLayer:onBtnPre()
    if self.m_endState and self.m_selecTurn <= self.m_curTurn then
        return
    end
    if self.m_selecTurn > 1 and self.m_selecTurn >= self.m_curTurn then
        self.m_selecTurn = self.m_selecTurn - 1
        self:refreshTurnView()
    end
end

function FactionOverviewLayer:onBtnNext()
    if self.m_selecTurn <= self.m_maxTurn and self.m_selecTurn <= self.m_curTurn then
        self.m_selecTurn = self.m_selecTurn + 1
        self:refreshTurnView()
    end
end

function FactionOverviewLayer:tryCleanNextReqAct(  )
	if self:getActionByTag(ReqActTag) then
		self:stopActionByTag(ReqActTag)
	end
end

function FactionOverviewLayer:addDownScrollToNode()
    local listViewSize = self.ui.m_listNode:getContentSize()
    if self.m_tableViewList then
        self.m_tableViewList:removeFromParent()
        self.m_tableViewList = nil
    end

    local function createFunc(index)
        local cell = Drequire('game.NewWorld.overview.FactionOverviewBannerCell'):create({
            params = self.m_bannerData[index + 1],
            index = index+1,
            viewSize = listViewSize,
        })
        return cell
    end
    local function refreshFunc(cell, index)
        cell:refresh({
            params = self.m_bannerData[index + 1],
            index = index+1,
            viewSize = listViewSize,
        })
    end
    local function cellMoveEvent(cell, index)
        if self.m_autoMove then
            self.m_autoMove = false
        elseif self.m_autoMove == false then
            self:tryCleanNextReqAct(  )
        end
        self.curMoveIndex = index
        self.m_curCell = cell
        self.touchMoveBtnIndex = nil
        -- self:addChangePointTag()
    end

    self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = self.m_recordCount,
        cellSize    = listViewSize,
    })

    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(0, true)
        self.curMoveIndex = 0
        self.m_curCell = self.m_tableViewList:cellAtIndex(0)
    end
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(self.m_tableViewList)
end

function FactionOverviewLayer:refreshTableView()
    local m_curIndex = self.curMoveIndex
    self.m_tableViewList:reloadData()
    self.m_tableViewList:moveNextCell(m_curIndex, true)
end

function FactionOverviewLayer:initBtnEvent(  )
    if self.m_recordCount <= 1 then
        self.ui.m_btnNode:setVisible(false)
        return
    end
    self.ui.m_btnLeft:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(0)
    end, CCControlEventTouchUpInside)

    self.ui.m_btnRight:addHandleOfControlEvent(function(eventName,sender)
        self:touchMoveCell(1)
    end, CCControlEventTouchUpInside)
end

function FactionOverviewLayer:touchMoveCell( side )
    if self.touchMoveBtnIndex == nil and self.m_tableViewList then
        local index = self.curMoveIndex - 1 + side * 2
        self.m_tableViewList:moveNextCell(index)
        self.touchMoveBtnIndex = true 
    end
end

function FactionOverviewLayer:addChangePointTag()
    if self.m_recordCount <= 1 then
        return
    end
    
    if not self.m_hadInitPoint then
        self.m_hadInitPoint = true
        local leftBeginPos = -50 * math.floor(self.m_recordCount/2)
        if self.m_recordCount%2 == 0 then 
            leftBeginPos = -25 
        end
        for i=1,self.m_recordCount do
            local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
            self.ui.m_pointNode:addChild(pointBg)
            pointBg:setTag(i)
            pointBg:setPositionX(leftBeginPos + (i - 1) * 50)
        end
        local pointSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
        self.ui.m_pointNode:addChild(pointSpr)
        self.m_pointSpr = pointSpr
    end
    self.m_pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(self.curMoveIndex+1):getPositionX())
end

function FactionOverviewLayer:getTouchBoxEv(  )
    local touchBoxEv = self.m_touchBoxEv
    if not touchBoxEv then
        touchBoxEv = utils.getEventClass(  ):create()
        self.m_touchBoxEv = touchBoxEv
    end
    return touchBoxEv
end

function FactionOverviewLayer:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    local curFactionState = self.m_curFactionState
    local leftTimeTxt = ""
    if curFactionState == FACTION_STATE.WAITING_STATE then          -- 准备阶段
        leftTimeTxt = "672008"
    elseif curFactionState == FACTION_STATE.MATCHING_STATE then     -- 宣战阶段
        leftTimeTxt = "671980"
    elseif curFactionState == FACTION_STATE.ANNOUNCING_STATE then   -- 公示阶段
        leftTimeTxt = "671997"
    elseif curFactionState == FACTION_STATE.FIGHTING_STATE then     -- 纷争阶段
        leftTimeTxt = "52248019"
    elseif curFactionState == FACTION_STATE.AWARD_STATE then        -- 结算
        leftTimeTxt = "672006"
    elseif curFactionState == FACTION_STATE.FINAL_RANK_STATE then   -- 冲刺
        leftTimeTxt = "52248074"
    elseif curFactionState == FACTION_STATE.FINAL_AWARD_STATE then  -- 兑换
        leftTimeTxt = "52248075"
    elseif curFactionState == FACTION_STATE.CLOSE_STATE then  -- 关闭
        leftTimeTxt = ""
    end
    local endTime = tonumber(self.m_dataInfo.endTime or 0) / 1000
    self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
        if last > 0 then
            self.ui.m_timeNode:removeAllChildren()
            local txt = string.join('', '<s 16><c DAA656FF>', getLang(leftTimeTxt), '<s 16><c FA090EFF>', CC_SECTOA(last))
            local contentLabel = IFHyperlinkText:call("create",txt,cc.size(480,0), false, false)
            contentLabel:setAnchorPoint(ccp(0, 0.5))
            self.ui.m_timeNode:addChild(contentLabel)
        else
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
        end
    end)
end

function FactionOverviewLayer:refreshGivelikeMain()
    local powerKing = self.m_gl_ctrl.m_presentMain.powerKing
    local kingPic = powerKing.kingHeadIcon
    local node = CCCommonUtilsForLua:makeRolePortrait(kingPic)
    if node then
        node:setScale(0.6)
        self.ui.m_playerNode:removeAllChildren()
        self.ui.m_playerNode:addChild(node,1)
    end
    --铭牌
    if not string.isNilOrEmpty(powerKing.avatarId) then
        local statusId = powerKing.avatarId
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
        if ainfo then 
            local skinName = ainfo:call("getName")
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
            if avatarShow then
                self.ui.m_nameNode:removeAllChildren()
                self.ui.m_nameNode:addChild(avatarShow)
                self.ui.m_defaultNP:setVisible(false)
            end
        end
    end
    local kingName = powerKing.kingName
    local serverId = powerKing.serverId
    if kingName and serverId then
        local name = "#" .. serverId .. " " .. kingName
        self.ui.m_playerName:setString(name)--显示纷争之王名字和服务器
    end
    self.ui.m_numCount:setString('x' .. self.m_gl_ctrl.m_presentMain.count)
end

function FactionOverviewLayer:onClickFabulous()
    if self.m_gl_ctrl:getPresentFabulous() then
        self.m_gl_ctrl:reqPresentFabulous()
    end
end

function FactionOverviewLayer:parseGivelikeFabulous()
    self.ui.m_numCount:setString('x' .. self.m_gl_ctrl.m_presentFabulous.count)
    local utils = cc.FileUtils:getInstance()
	local wpath = utils:getWritablePath()
	local dpath = wpath .. "dresource/"
    local json = dpath .. "skinparticle/givelike.json"
    local atlas = dpath .. "sk_givelike.atlas"
    if utils:isFileExist(json) and utils:isFileExist(atlas) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if nil ~= animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", true)
            animationObj:setPositionY(-200)
            self.ui.m_playerNode:addChild(animationObj,0)
        end
    end
end

function FactionOverviewLayer:onClickGoList()
    local kingData = self.m_gl_ctrl.m_presentMain.powerKing
    local kingName = not string.isNilOrEmpty(kingData.kingName) and kingData.kingName or getLang('103073')
    local pic = not string.isNilOrEmpty(kingData.kingHeadIcon) and kingData.kingHeadIcon or 'g044'
    local param = {
        kingHeadIcon=pic,
        kingName = kingName,
        kingServer = kingData.serverId,
        kingSeasonId = kingData.seasonId,
        avatarId = kingData.avatarId,
    }
    local view = Drequire("game.NewWorld.like.GiveLikeList"):create(param)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

return FactionOverviewLayer