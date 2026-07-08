---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报详情视图类
---------------------------------------------------------------------------------------------
local colorDefeat = cc.c3b(229, 217, 206)
local colorVictory = cc.c3b(255, 203, 45)

local PveBattleReportDetailView = class("PveBattleReportDetailView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:ctor(mailUid)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:doResourceByCommonIndex(1,true)
    utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportDetailView.ccbi",0,nil,true,{
        'onClickBtnBack','onBtnTextInfo','onBtnReplay','onBtnDataInfo','onBtnStrength'
    })
	self:initView(mailUid)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:initView(mailUid)
    self.m_mailUid = mailUid
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.pveReportMgr:getBattleReportCommod()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
    gNotifierCenter:listen(PveBattleReportEvents.ON_BATTLE_REPORT_DETAIL_BACK, self.refreshView, self)
    self.ui.m_massTeamSpr:setVisible(false)
    self:initStaticTxt()
    self.ui.m_replayNode:setVisible(false)
    self.ui.m_strenthRoot:setVisible(false)
    self.ui.m_txtReportNode:setVisible(CCCommonUtilsForLua:isFunOpenByKey("pve_text_battle_report"))
    self.ui.m_dataNode:setPositionY(-88)
    self.ui.m_rwdRoot:setVisible(false)
    self.m_commond:reqFightReportDetails(mailUid)
    return true
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化视图固定文本
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_textInfoDes, getLang('52630110')},
        {self.ui.m_replayTxtDes, getLang('52630111')},
        {self.ui.m_dataInfoDes, getLang('52630112')},
        {self.ui.m_strengthInfoDes, getLang('52630113')},
        {self.ui.m_upRow1, '1'},
        {self.ui.m_upRow2, '2'},
        {self.ui.m_downRow1, '1'},
        {self.ui.m_downRow2, '2'},
        {self.ui.m_rwdDesLbl, getLang('50030104')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnGetRwd, getLang('623012')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:refreshView()
    local data = self.m_query:getCurReportDetailData()
    local upPlayerData, downPlayerData = self.m_query:getEnemyAndMyPlayerData(data)
    self.m_upPlayerData = upPlayerData
    self.m_downPlayerData = downPlayerData

    local upFightInfos = upPlayerData.fightInfos
    self.ui.m_upRowLine:setVisible(sizen(upFightInfos) > 1)
    self.m_upNodeTbl = self:createRoleNode(upFightInfos, true)
    local downFightInfos = downPlayerData.fightInfos
    self.ui.m_downRowLine:setVisible(sizen(downFightInfos) > 1)
    self.m_downNodeTbl = self:createRoleNode(downFightInfos, false)

    local isWin = data.win == 1
    self.ui.m_winSpr1:setVisible(isWin)
    self.ui.m_winSpr2:setVisible(isWin)
    self.ui.m_loseSpr1:setVisible(not isWin)
    self.ui.m_loseSpr2:setVisible(not isWin)
    -- self.ui.m_strenthRoot:setVisible(not isWin)

    local point = PVEMapController:call("getTilePtByIndex", tonumber(data.pointId))
    -- 52630103=发生位置：{0}
    self.ui.m_battleDes1:setString(getLang("52630103", point.x .. ',' .. point.y))
    -- 52630104=战斗时间:{0}
    local changeTime = GlobalData:call("changeTime", atoi(data.startTime) / 1000)
    self.ui.m_battleDes2:setString(getLang("52630104", utils.foramtInstantTime(changeTime)))
    -- 52630105=总回合：{0}
    self.ui.m_battleDes3:setString(getLang('52630105', data.round))

    local resultTxt = isWin and getLang("52630101") or getLang("52630102")
    local is_mass = data.fightType == 2
    self.ui.m_massTeamSpr:setVisible(is_mass)
    if is_mass then
        self.ui.m_downNode:setVisible(true)
        self.ui.m_upNode:setVisible(true)
        self.ui.m_upTeamName:setString(self.m_query:getTeamNameWithData(upPlayerData))
        -- self.ui.m_downTeamName:setString(self.m_query:getTeamNameWithData(downPlayerData))
        self.ui.m_downTeamName:setString(getLang('52630107'))
        -- 52630452=集结
        resultTxt = string.join('', resultTxt, '(', getLang('52630452'), ')')
    else
        self.ui.m_downNode:setVisible(false)
        self.ui.m_upNode:setVisible(false)
    end
    self.ui.m_resultTxtDes:setString(resultTxt)
    if isWin then
        self.ui.m_resultTxtDes:setColor(colorVictory)
    else
        self.ui.m_resultTxtDes:setColor(colorDefeat)
    end

    self:setProcess(upPlayerData, true)
    self:setProcess(downPlayerData, false)
    self.m_data = data

    self:refreshRwdData()
end
---------------------------------------------------------------------------------------------
-- refreshRwdData -- 刷新奖励数据
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:refreshRwdData()
    local rwdData = self.m_data.rewardArray or {}
    if table.isNilOrEmpty(rwdData) and atoi(self.m_data.exp) <= 0 then
        return
    end
    self.ui.m_rwdRoot:setVisible(true)
    local rootNode = self.ui.m_iconNode
    local nodeOriSize = rootNode:getContentSize()
    local iconWidth = 75
	local iconCellWidth = 90
    if not table.isNilOrEmpty(rwdData) then
        for _,rwd in ipairs(rwdData) do
            if rwd.value and not rwd.value.num then
                rwd.value.num = rwd.value.rewardAdd
            end
            rwd.otherParams = { extraProperty = rwd.value.extraProperty }
        end
    end
    if atoi(self.m_data.exp) > 0 then
        table.insert(rwdData, 1, {
            type = RewardTypeConfig.R_GOODS,
            value = {
                itemId = '36012557',
                num = self.m_data.exp,
            }
        })
    end
	local rewardNum = sizen(rwdData)
    if rewardNum > 0 then
        local c_w = rewardNum * iconCellWidth
        local width = math.min(nodeOriSize.width,c_w)
        rootNode:removeAllChildren()
        local freeRwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
                iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
        rootNode:setContentSize(width,nodeOriSize.height)
        rootNode:addChild(freeRwdIcons)
    end
end
---------------------------------------------------------------------------------------------
-- setProcess -- 进度条设置
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:setProcess(data)
    local isUp = data.playerAB == self.m_query:getMyLocation()
    local aliveNum, allNum, leftScale, hurtScale = self.m_query:getTeamProcessWithData(data)
    local clipRed = isUp and self.ui.m_clipRed1 or self.ui.m_clipRed2
    local clipGreen = isUp and self.ui.m_clipGreen1 or self.ui.m_clipGreen2
    local lbBlood = isUp and self.ui.m_lbBlood1 or self.ui.m_lbBlood2

    lbBlood:setString(string.join('', aliveNum, '/', allNum))
    clipRed:setScaleX(hurtScale)
    clipGreen:setScaleX(leftScale)
end
---------------------------------------------------------------------------------------------
-- createRoleNode -- 创建角色节点
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:createRoleNode(fightInfos, isUp)
    if table.isNilOrEmpty(fightInfos) then
        return
    end
    -- 角色位置数据
    local posTbl = isUp and {
        [0] = { [0] = ccp(-150, -40), [1] = ccp(0, -40), [2] = ccp(150, -40)  },
        [1] = { [0] = ccp(-150, 70), [1] = ccp(0, 70), [2] = ccp(150, 70) },
    } or {
        [0] = { [0] = ccp(-150, 30), [1] = ccp(0, 30), [2] = ccp(150, 30)  },
        [1] = { [0] = ccp(-150, -80), [1] = ccp(0, -80), [2] = ccp(150, -80) },
    }
    local baseNode = isUp and self.ui.m_upRoleBase or self.ui.m_downRoleBase
    local nodeTbl = {}
    if sizen(fightInfos) == 1 then
        local roleNode = Drequire("game.PVE2023.PveReport.View.PveBattleReportRoleNode"):create(fightInfos[1], isUp)
        baseNode:addChild(roleNode)
    else
        for k, v in ipairs(fightInfos) do
            local roleNode = Drequire("game.PVE2023.PveReport.View.PveBattleReportRoleNode"):create(v, isUp)
            local col = atoi(v.col)
            local row = atoi(v.row)
            local pos = posTbl[row][col]
            roleNode:setPosition(pos)
            nodeTbl[row] = nodeTbl[row] or {}
            nodeTbl[row][col] = roleNode
            baseNode:addChild(roleNode)
        end
        -- 按策划需求，重置下位置
        for idx = 0, 1 do
            local nodeRowNum = nodeTbl[idx] and sizen(nodeTbl[idx]) or 0
            if nodeRowNum == 1 then
                nodeTbl[idx][0]:setPosition(posTbl[idx][1])
            elseif nodeRowNum == 2 then
                local pos_x = -75
                local pos_y = posTbl[idx][1].y
                if nodeTbl[idx][0] then
                    nodeTbl[idx][0]:setPosition(pos_x, pos_y)
                    pos_x = 75
                end
                if nodeTbl[idx][1] then
                    nodeTbl[idx][1]:setPosition(pos_x, pos_y)
                    pos_x = 75
                end
                if nodeTbl[idx][2] then
                    nodeTbl[idx][2]:setPosition(pos_x, pos_y)
                end
            end
        end
    end
    return nodeTbl
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onEnter()
    self.ui.m_labelTitle:setString(getLang('52630100'))
    UIComponent:call("showPopupView", 5)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onExit()
end
---------------------------------------------------------------------------------------------
-- onClickBtnBack -- 点击返回按钮
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end
---------------------------------------------------------------------------------------------
-- onBtnTextInfo -- 查看文字战报
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onBtnTextInfo()
	local view = Drequire("game.PVE2023.PveReport.View.PveBattleReportTextView"):create(self.m_data)
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- onBtnReplay -- 查看回放
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onBtnReplay()
    LuaController:flyHint("","",getLang("103073")) -- 敬请期待
end
---------------------------------------------------------------------------------------------
-- onBtnDataInfo -- 查看战报数据
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onBtnDataInfo()
    if table.isNilOrEmpty(self.m_data) then
        return
    end
	local view = Drequire("game.PVE2023.PveReport.View.PveBattleReportDataView"):create(self.m_data)
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- onBtnDataInfo -- 点击强化
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onBtnStrength()
    LuaController:flyHint("","",getLang("103073")) -- 敬请期待
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveBattleReportDetailView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
return PveBattleReportDetailView
