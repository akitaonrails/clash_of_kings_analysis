---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报详情数据视图类
---------------------------------------------------------------------------------------------
local PveBattleReportDataView = class("PveBattleReportDataView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportDataView.ccbi",0,nil,true,{
        'onClickBtnBack','onClickTabBtn'
    })
	self:initView(params)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:initView(data)
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
    self.m_curIdx = 1
    
    self.m_data = data
    local enemyPlayerData, myPlayerData = self.m_query:getEnemyAndMyPlayerData(data)
    self.m_enemyPlayerData = enemyPlayerData
    self.m_myPlayerData = myPlayerData

    self:initTableView()
    self:initStaticTxt()
    self:refreshView()
    return true
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化视图静态文本
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_upRow1, '1'},
        {self.ui.m_upRow2, '2'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnTab1, getLang('45000773')},
        {self.ui.m_btnTab2, getLang('45000772')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:refreshView()
    local isEnemy = self.m_curIdx == 1
    self.ui.m_btnTab1:setHighlighted(isEnemy)
    self.ui.m_btnTab2:setHighlighted(not isEnemy)
    self.ui.m_enemyBg:setVisible(isEnemy)
    self.ui.m_myBg:setVisible(not isEnemy)
    local midLineSprName = isEnemy and 'BattleReportPVE_bg_04.png' or 'BattleReportPVE_bg_05.png'
    utils.resetSpriteFrame(self.ui.m_midLine, midLineSprName, midLineSprName)
    self.ui.m_midLine:setPreferredSize(cc.size(500,3))
    local curSelectData = isEnemy and self.m_enemyPlayerData or self.m_myPlayerData
    self.ui.m_loseSpr:setVisible(self.m_data.win ~= curSelectData.playerAB)
    self.ui.m_winSpr:setVisible(self.m_data.win == curSelectData.playerAB)
    self.ui.m_multiRowLine:setVisible(sizen(curSelectData.fightInfos) > 1)
    self:createRoleNode(curSelectData.fightInfos, isEnemy)
    self.ui.m_teamName:setString(self.m_query:getTeamNameWithData(curSelectData))
    self:setProcess(curSelectData)

    local data = self.m_query:getSelectDetailData(isEnemy)
    self:setTableViewDataSource('m_listView', data)
end
---------------------------------------------------------------------------------------------
-- createRoleNode -- 创建角色节点
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:createRoleNode(fightInfos, isEnemy)
    if table.isNilOrEmpty(fightInfos) then
        return
    end
    -- 角色位置数据
    local posTbl = {
        [0] = { [0] = ccp(-150, -40), [1] = ccp(0, -40), [2] = ccp(150, -40)  },
        [1] = { [0] = ccp(-150, 70), [1] = ccp(0, 70), [2] = ccp(150, 70) },
    }
    self.ui.m_roleBase:removeAllChildren()
    local baseNode = self.ui.m_roleBase
    local nodeTbl = {}
    if sizen(fightInfos) == 1 then
        local roleNode = Drequire("game.PVE2023.PveReport.View.PveBattleReportRoleNode"):create(fightInfos[1], isEnemy)
        baseNode:addChild(roleNode)
    else
        for k, v in ipairs(fightInfos) do
            local roleNode = Drequire("game.PVE2023.PveReport.View.PveBattleReportRoleNode"):create(v, isEnemy)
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
function PveBattleReportDataView:onEnter()
    self.ui.m_labelTitle:setString(getLang('52630112'))
    UIComponent:call("showPopupView", 5)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:onExit()
end
---------------------------------------------------------------------------------------------
-- onClickBtnBack -- 点击返回按钮
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end
---------------------------------------------------------------------------------------------
-- onClickTabBtn -- 点击tab页按钮
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:onClickTabBtn(pSender, event)
    self.m_curIdx = pSender:getTag()
    self:refreshView()
end
---------------------------------------------------------------------------------------------
-- setProcess -- 进度条设置
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:setProcess(data)
    local aliveNum, allNum, leftScale, hurtScale = self.m_query:getTeamProcessWithData(data)
    self.ui.m_lbBlood:setString(string.join('', aliveNum, '/', allNum))
    self.ui.m_clipRed:setScaleX(hurtScale)
    self.ui.m_clipGreen:setScaleX(leftScale)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveReport.View.PveBattleReportDataCell", 1, 5, "PveBattleReportDataCell")
    -- self.ui.m_listView:setTouchEnabled(false)
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end
---------------------------------------------------------------------------------------------
-- cellSizeForTable -- tableview获取Cell尺寸
---------------------------------------------------------------------------------------------
function PveBattleReportDataView:cellSizeForTable(tab, idx)
    if idx == 0 then
        return 640, 80
    else
        return 640, 50
    end
end
return PveBattleReportDataView
