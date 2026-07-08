--@Description: 匹配作战结算界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-09 14:36:52
local TeamBattleResultView = class("TeamBattleResultView",PopupBaseView)
local PlayerItemNode = Drequire("game.knightActivity.teamBattle.PlayerItemNode")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

local spriteNumNameTbl = {
    [1] = "Num_knight_5v5_0.png",
    [2] = "Num_knight_5v5_1.png",
    [3] = "Num_knight_5v5_2.png",
    [4] = "Num_knight_5v5_3.png",
    [5] = "Num_knight_5v5_4.png",
    [6] = "Num_knight_5v5_5.png ",
}

function TeamBattleResultView:ctor(controller,isTotal)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamBattleResultView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn","onClickCancelBtn","onClickNextBtn","onClickExchangeBtn","onClickHistoryBtn"})
    self.m_controller = controller
    self.m_isTotal = isTotal
    self:initView()    
end

function TeamBattleResultView:initView()
    self:initUI()
    self:initPlayerNodes()
    if self.m_isTotal then
        self:parseTotalResult()
    else
        self:parseSingleResult()
    end
end

function TeamBattleResultView:initUI( )
    local viewSize = self.ui.m_nodeList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(scrollView)
    self.scrollView = scrollView
    if viewSize.height > 370 then
        self.scrollView:setTouchEnabled(false)
    end
    local nowRound = self.m_controller:getBattleCurRound()
    local totalRound = self.m_controller:getBattleTotalRound()
    self.ui.m_matchStateLbl:setString(getLang("682046",nowRound,totalRound))--682046=第{0}/{1}局
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("682069"))
    --隐藏调整按钮
    self.ui.m_exchangeBtn:setVisible(false)
    if self.m_isTotal then
        self.ui.m_scorePanelNode:setVisible(false)
        self.ui.m_scoreNode:setScale(1)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_nextBtn, getLang("682080"))        
        self.ui.m_tipsLbl2:setString(getLang("682077"))
        --682077=本次参与奖励，将通过邮件发送        
    else        
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_nextBtn, getLang("682068"))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_exchangeBtn, getLang("682070"))        
        self.ui.m_tipsLbl1:setString(getLang("682071"))
        --682071=说明：胜方输出最高的玩家，在下一场战斗中，将不能更换位置。
    end

end

--设置玩家Node
function TeamBattleResultView:initPlayerNodes( )
    local offset_y = 160
    self.attTeamList = self.m_controller._attTeamPlayerList --我方阵营数据
    self.defTeamList = self.m_controller._defTeamPlayerList --敌方阵营数据
    local groupNum = #self.attTeamList --3V3
    self.m_leftNodes = {}
    self.m_rightNodes = {}

    self.scrollView:getContainer():removeAllChildren()
    local m_leftNode = cc.Node:create()
    local m_rightNode = cc.Node:create()
    self.scrollView:addChild(m_leftNode)
    self.scrollView:addChild(m_rightNode)
    local y = offset_y * groupNum
    m_leftNode:setPosition(ccp(70,y))
    m_rightNode:setPosition(ccp(570,y))
        
    local function addPlayerHead(pNode,type,num)
        local center = (num+1)/2
        for i=1, num do            
            local node = PlayerItemNode:create({type=type})
            local _y = (1-i)*offset_y - offset_y/2
            node:setPositionY(_y)
            pNode:addChild(node)
            if type == 5 then
                table.insert(self.m_leftNodes,node)
                local info = self.attTeamList[i]
                node:setPlayerData(info)
                node:setPositionX(-350)
            else
                table.insert(self.m_rightNodes,node)
                local info = self.defTeamList[i]
                node:setPlayerData(info) 
                node:setPositionX(350)             
            end
            node:setScaleY(0.1)
            local scale_to = cc.ScaleTo:create(0.35,1,1)
            local move_to = cc.MoveTo:create(0.35,ccp(0,_y))             
            local delay = cc.DelayTime:create(0.3*i)            
            node:runAction(cc.Sequence:create(delay,move_to,scale_to))
        end
    end
    
    addPlayerHead(m_leftNode,5,groupNum)
    addPlayerHead(m_rightNode,6,groupNum)
    self.scrollView:setContentSize(cc.size(640,offset_y*groupNum))
    local viewSize = self.ui.m_nodeList:getContentSize()
    self.scrollView:setContentOffset(ccp(0,viewSize.height - y))
end

--@desc:解析某一单场结果
function TeamBattleResultView:parseSingleResult( )
    local curRound = self.m_controller:getBattleCurRound() --当前轮次
    local totalData = self.m_controller._battleResult
    local curResultData = totalData[curRound]
    local hasWin = false
    local leftNum = tonumber(curResultData.attWin)
    local rightNum = tonumber(curResultData.defWin)
    hasWin = leftNum >= rightNum
    if not self.m_controller._isSelfAtt then
        --swap
        local t = leftNum
        leftNum = rightNum
        rightNum = t
        hasWin = not hasWin
    end
    self.ui.m_attKillLbl:setString("X"..leftNum)
    self.ui.m_defKillLbl:setString("X"..rightNum)
    performWithDelay(self.ui.m_titleSpineNode, function() self:setCityParticleAni(hasWin) end, 1)
    
    --单局结算的分数为累计的胜利次数
    local attWinNum = self.m_controller:getTotalWinTimes()
    local defWinNum = math.max(curRound - attWinNum, 0)
    self:showScoreAni(attWinNum,defWinNum)
          
    local function getMVPIndex(  )
        local t1 = -1
        local t2 = -1
        local mvp_att = -1
        local mvp_def = -1
        for index, pInfo in ipairs(curResultData.rowInfos or {}) do
            local attDmg = atoi(pInfo.attDmg)
            local defDmg = atoi(pInfo.defDmg)
            if t1 < attDmg then
                t1 = attDmg
                mvp_att = index
            end
            if t2 < defDmg then
                t2 = defDmg
                mvp_def = index
            end
        end
        return mvp_att,mvp_def
    end
    local mvp_att ,mvp_def = getMVPIndex()
    local attDamageTotal,defDamageTotal = 0,0
    for index, pInfo in ipairs(curResultData.rowInfos or {}) do
        local attUid = pInfo.attUid
        local isArmyWin = pInfo.isAtkWin == "1" and "0" or "1"
        local attNode = self:getPlayerNodeByUid(attUid)
        attDamageTotal = attDamageTotal + atoi(pInfo.attDmg)
        defDamageTotal = defDamageTotal + atoi(pInfo.defDmg)        
        if attNode then
            attNode:setBattleResultData({kill = pInfo.isAtkWin,damage=pInfo.attDmg,isMVP=index == mvp_att},true)
        end
        local defUid = pInfo.defUid
        local defNode = self:getPlayerNodeByUid(defUid)
        if defNode then
            defNode:setBattleResultData({kill = isArmyWin,damage=pInfo.defDmg,isMVP=index == mvp_def},true)
        end        
    end
    if not self.m_controller._isSelfAtt then
        local t = attDamageTotal
        attDamageTotal = defDamageTotal
        defDamageTotal = t
    end
    self.ui.m_attDamageLbl:setString("X"..attDamageTotal)         
    self.ui.m_defDamageLbl:setString("X"..defDamageTotal)
end

--处理界面上积分信息
function TeamBattleResultView:parseTotalResult()
    local curRound = self.m_controller:getBattleCurRound() --当前轮次
    if curRound ~= 3 then
        return
    end
    local totalData = self.m_controller._battleResult
    local curResultData = totalData[curRound]

    local leftNum = self.m_controller:getTotalWinTimes()
    local rightNum = 3 - leftNum 
    local hasWin = leftNum > rightNum --三局两胜
    performWithDelay(self.ui.m_titleSpineNode, function() self:setCityParticleAni(hasWin) end, 1)
    self:showScoreAni(leftNum,rightNum)    

    local function calculateTotal()
        local attPlayer = {}
        local defPlayer = {}
        for k,v in pairs(self.attTeamList) do
            attPlayer[v.uid] = {kill = 0, damage = 0}
        end
        for k,v in pairs(self.defTeamList) do
            defPlayer[v.uid] = {kill = 0, damage = 0}
        end
        for _, data in pairs(totalData or {}) do
            for index, pInfo in ipairs(data.rowInfos or {}) do
                local attUid = pInfo.attUid
                local defUid = pInfo.defUid                
                local defKillNum = pInfo.isAtkWin == "1" and 0 or 1
                if self.m_controller._isSelfAtt and attPlayer[attUid] then
                    attPlayer[attUid].kill = attPlayer[attUid].kill + atoi(pInfo.isAtkWin)
                    attPlayer[attUid].damage = attPlayer[attUid].damage + atoi(pInfo.attDmg)
                    defPlayer[defUid].kill = defPlayer[defUid].kill + defKillNum
                    defPlayer[defUid].damage = defPlayer[defUid].damage + atoi(pInfo.defDmg)
                else
                    defPlayer[attUid].kill = defPlayer[attUid].kill + atoi(pInfo.isAtkWin)
                    defPlayer[attUid].damage = defPlayer[attUid].damage + atoi(pInfo.attDmg)

                    attPlayer[defUid].kill = attPlayer[defUid].kill + defKillNum
                    attPlayer[defUid].damage = attPlayer[defUid].damage + atoi(pInfo.defDmg)
                end                        
            end
        end
        
        return attPlayer, defPlayer
    end

    local function setPlayerNode(tbl)
        for uid,info in pairs(tbl) do
            local node = self:getPlayerNodeByUid(uid)
            if node then
                node:setBattleResultData({kill = info.kill,damage=info.damage,isMVP=false},false)
            end
        end
    end

    local att,def = calculateTotal()
    setPlayerNode(att)
    setPlayerNode(def)

    local myUid = PlayerInfoController:getUid()
    for _, pInfo in pairs(self.attTeamList) do
        if pInfo.uid == myUid then
            local text = getLang("682078",pInfo.winScore) .."\n"
            text = text..getLang("682079",pInfo.killScore)
            self.ui.m_tipsLbl1:setString(text)
            break
        end
    end
    
end

function TeamBattleResultView:showScoreAni(leftNum,rightNum)
    local sf = CCLoadSprite:call("getSF",spriteNumNameTbl[leftNum+1])
    if sf then
        self.ui.m_leftNum:setSpriteFrame(sf)
    end
    sf = CCLoadSprite:call("getSF",spriteNumNameTbl[rightNum+1])
    if sf then
        self.ui.m_rightNum:setSpriteFrame(sf)
    end

    local function flip(node)
        node:stopAllActions()        
        node:setScaleX(0)
        local delay = cc.DelayTime:create(0.8)
        local scale = cc.ScaleTo:create(0.75,1,1)
        node:runAction(cc.Sequence:create(delay,scale))
    end
    flip(self.ui.m_leftNum)
    flip(self.ui.m_rightNum)
end

function TeamBattleResultView:getPlayerNodeByUid(uid)
    for k,v in pairs(self.m_leftNodes) do
        if v:getPlayerUid() == uid then
            return v
        end
    end
    for k,v in pairs(self.m_rightNodes) do
        if v:getPlayerUid() == uid then
            return v
        end
    end
end

function TeamBattleResultView:onEnter( )
    registerScriptObserver(self,self.gobackBattleView,KnightActConstData.NOTIFI.battleViewUpdate)
end

function TeamBattleResultView:onExit( )
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.battleViewUpdate)
    if self.m_isTotal then
        self.m_controller:clearGroupAndBattleData()
    end
end

function TeamBattleResultView:gobackBattleView( )
    PopupViewController:call("goBackPopupView")
end

function TeamBattleResultView:onClickClose()
	PopupViewController:call("goBackPopupView")
end

function TeamBattleResultView:onClickFaqBtn()
	
end

function TeamBattleResultView:onClickNextBtn()
    PopupViewController:call("goBackPopupView")
    if self.m_isTotal then
        local KnightActivityController = require("game.knightActivity.KnightActivityController"):getInstance()
        KnightActivityController:openMainView()
    end
end

function TeamBattleResultView:onClickHistoryBtn()
    local needClear = self.m_isTotal
    if self.m_isTotal then 
        self.m_isTotal = false
    end
    --打开战斗历史界面
    self.m_controller:openBattleMailView()
    if needClear then
        --退出界面时清理数据
        self.m_isTotal = needClear
    end
end

function TeamBattleResultView:onClickExchangeBtn()
	PopupViewController:call("goBackPopupView")
end

--添加界面动画
function TeamBattleResultView:setCityParticleAni(isWin)
    --标题动画
	self.ui.m_titleSpineNode:removeAllChildren()
	local animationName = "deffat"
	local battle_result_par_name1 = "deffat_lizi1.plist"
	local battle_result_par_name2 = "deffat_lizi2.plist"
	local scale1 = 1
	local scale2 = 1.5

	if isWin then -- 赢了
		animationName = "victory" 
		battle_result_par_name1 = "victory_lizi1.plist"
		battle_result_par_name2 = "victory_lizi2.plist"
		scale1 = 0.7
		scale2 = 1
	end

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local battle_result_par_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name1)
	local battle_result_par_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name2)
	battle_result_par_1:setPosition(0, 0)
	battle_result_par_1:setScale(scale1)
	battle_result_par_2:setPosition(0, 0)
	battle_result_par_2:setScale(scale2)
    self.ui.m_titleSpineNode:addChild(battle_result_par_2)
    self.ui.m_titleSpineNode:addChild(battle_result_par_1)

	local json = "lianmengjiesuan.json"
	local atlas = "sk_lianmengjiesuan.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, animationName, false)
			animationObj:setPosition(0, 0)
			self.ui.m_titleSpineNode:addChild(animationObj)
		end
	end
    self.ui.m_titleSpineNode:setScale(0.7)
    
    --背景动画
    self.ui.m_bgSpineNode:removeAllChildren()
    if self.m_isTotal then --最后一轮在展示
        --plist
        local params = {}
        params.parNode = self.ui.m_bgSpineNode    
        params.tblParticles = {"knightActMatching_star_blue.plist","knightActMatching_star_red.plist"}
        params.tblPositions = {ccp(420,0),ccp(-420,0)}   
        createParticlesNode(params)
            
        local skin_file = rootPath .. "sk_KnightActMatching.atlas" 
        local skin_json = rootPath .. "sk_KnightActMatching.json"
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if cktx then
                cktx:setToSetupPose()        	
                cktx:setAnimation(0, "blue_red", true)            
                self.ui.m_bgSpineNode:addChild(cktx)
            
            end
        end
    end
end

return TeamBattleResultView