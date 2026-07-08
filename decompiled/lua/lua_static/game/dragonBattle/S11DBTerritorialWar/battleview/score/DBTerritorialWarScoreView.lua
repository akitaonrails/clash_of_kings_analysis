--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            勇士积分                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarScoreView = class("DBTerritorialWarScoreView", function() 
    return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarScoreView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
	local view = DBTerritorialWarScoreView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.score.DBTerritorialWarScoreView_ui"):create(view, 0)

    local netdata = {}
    --分类--
    netdata.mvp = {}
    netdata.mvp["1"] = nil
    netdata.mvp["2"] = nil
    netdata.team = {}
    netdata.team["1"] = {}
    netdata.team["2"] = {}

    for _, v in pairs(data) do    
        local playerScoreInfo = {
                                type        = 2, 
                                name        = v.name, 
                                score       = tonumber(v.score), 
                                open        = false, 
                                buildingNum = 0
                            }

        --根据不同的 scoreType分数类型，进行赋值
        for _, value in pairs(v.scoreDetails) do
            if value.scoreType == "0" then 
                playerScoreInfo.buildingNum = playerScoreInfo.buildingNum + value.score
            end
            if value.scoreType == "1" then 
                playerScoreInfo.buildingNum = playerScoreInfo.buildingNum + value.score
            end
            if value.scoreType == "2" then 
                playerScoreInfo.killNum = value.score
            end
            if value.scoreType == "3" then 
                playerScoreInfo.defenseNum = value.score
            end
        end

        playerScoreInfo.canOpen   = true
        playerScoreInfo.campColor = "blue"
        if v.campId == DBTerritorialWarController.CampType.RED then
            playerScoreInfo.campColor = "red"
        end

        --根据阵营，放入不同的数组
        table.insert(netdata.team[v.campId], playerScoreInfo)

        --判断当前玩家是否为mvp
        if netdata.mvp[v.campId] == nil or tonumber(netdata.mvp[v.campId].score) < tonumber(v.score) then 
            netdata.mvp[v.campId] = { 
                                    type      = 1, 
                                    camp      = string.join("", v.abbr, "#", v.serverId), 
                                    mvp       = v.name, 
                                    score     = tonumber(v.score), 
                                    campColor = playerScoreInfo.campColor,
                                    canOpen   = false
                                }
        end
    end

    netdata.all   = {}
    netdata.team1 = netdata.team["1"]
    netdata.team2 = netdata.team["2"]

    -- if netdata.mvp["1"] ~= nil then 
    --     table.insert(netdata.all, netdata.mvp["1"])
    -- end

    -- if netdata.mvp["2"] ~= nil then 
    --     table.insert(netdata.all, netdata.mvp["2"])
    -- end

    --按不同类型数据排序
    table.sort( netdata.team1, function (a, b)
        return a.score > b.score
    end)

    table.sort( netdata.team2, function (a, b)
        return a.score > b.score
    end)

    -- table.sort( netdata.all, function (a, b)
    --     return a.score > b.score
    -- end)

	view:initView(netdata)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             默认显示第一列，mvp排行                                                             *
 *             优先显示玩家所在阵营列                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:initView(data)
    self.data = data 
    self:call("setTitleName", getLang("52525287")) --52525287=勇士积分

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_switch1,  getLang("52525288")) --52525288=全部
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_switch2,  getLang("52525289")) --52525289=混沌阵营
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_switch3,  getLang("52525290")) --52525290=守序阵营
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_leaveBtn, getLang("52525297")) --52525297=离开战场
    
    self.ui.m_des1:setString(getLang("52525291")) --52525291=阵营
    self.ui.m_des2:setString(getLang("52525292")) --52525292=MVP
    self.ui.m_des3:setString(getLang("52525287")) --52525287=勇士积分
    self.ui.m_des2:setVisible(true)

    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local size = self:getContentSize()
    self.ui.m_list:setViewSize( cc.size(size.width, size.height - 300) )
    self.ui.m_list:setDelegate()
    self.ui.m_list:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)

    self.ui.m_leftZhu:setContentSize(cc.size(140, size.height - 85))
    self.ui.m_rightZhu:setContentSize(cc.size(140, size.height - 85))

    -- self:swtich1()
    -- 0 红 1 蓝
    if DBTerritorialWarController.getInstance():getSelfCampId() == tonumber(DBTerritorialWarController.CampType.RED) then 
        self:swtich2()
    else
        self:swtich3()
    end
end

 --[[********************************************************************************************
 * cellSizeForTable -- cellSizeForTable                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:cellSizeForTable(view, idx)
    if self.selectedIndex == 2 and self.data.team1[idx+1].open then 
        return 640, 130
    end
    if self.selectedIndex == 3 and self.data.team2[idx+1].open then 
        return 640, 130
    end
    return 640, 90
end

 --[[********************************************************************************************
 * reloadTabelView -- reloadTabelView                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:reloadTabelView()
    self.ui.m_list:reloadData()
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:onEnter()
    registerScriptObserver(self, self.reloadTabelView, "MSG_DBTERRITORIALWAR_SOURCE_HEIGHT_CHANGE")
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:onExit()
    unregisterScriptObserver(self, "MSG_DBTERRITORIALWAR_SOURCE_HEIGHT_CHANGE")
end

 --[[********************************************************************************************
 * swtich1 -- 切换到第一列，mvp排行                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:swtich1()
    self.ui.m_switch1:setEnabled( false )
    self.ui.m_switch2:setEnabled( true  )
    self.ui.m_switch3:setEnabled( true  )
    self.ui.m_des3:setPositionX(  538   )
    self.selectedIndex = 1
    self.ui.m_des1:setString(getLang("52525291")) --52525291=阵营
    self.ui.m_des2:setVisible(true)

    for _, v in pairs(self.data.all) do
        v.open = false
    end

    self.ui:setTableViewDataSource("m_list", self.data.all) 
end

 --[[********************************************************************************************
 * swtich2 -- 切换到第二列，红方 排行                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:swtich2()
    self.ui.m_switch1:setEnabled( true  )
    self.ui.m_switch2:setEnabled( false )
    self.ui.m_switch3:setEnabled( true  )
    self.ui.m_des3:setPositionX(  500   )
    self.selectedIndex = 2
    self.ui.m_des1:setString(getLang("52525293")) --52525293=领主
    self.ui.m_des2:setVisible(false)

    for _, v in pairs(self.data.team1) do
        v.open = false
    end

    self.ui:setTableViewDataSource("m_list", self.data.team1) 
end

 --[[********************************************************************************************
 * swtich3 -- 切换到第三列，蓝方 排行                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:swtich3()
    self.ui.m_switch1:setEnabled( true  )
    self.ui.m_switch2:setEnabled( true  )
    self.ui.m_switch3:setEnabled( false )
    self.ui.m_des3:setPositionX(  500   )
    self.selectedIndex = 3
    self.ui.m_des1:setString(getLang("52525293")) --52525293=领主
    self.ui.m_des2:setVisible(false)

    for _, v in pairs(self.data.team2) do
        v.open = false
    end

    self.ui:setTableViewDataSource("m_list", self.data.team2) 
end

 --[[********************************************************************************************
 * leaveBattleGround -- 离开战场                                                                *
 *                      此操作会跨服，切换回游戏服                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:leaveBattleGround()
    local time = CCCommonUtilsForLua:getPropByIdGroup("data_config","territorialWar","k1")
    YesNoDialog:call("showYesNoFun", getLang("52525437", time), --52525437=退出后再次进入该战场需要等待{0}分钟，确认退出？
                cc.CallFunc:create(function() 
                    DBTerritorialWarController.getInstance():leave() 
                end), 
                getLang("confirm"), nil, getLang("cancel_btn_label"))
end

 --[[********************************************************************************************
 * onShowHelp -- 弹出勇士积分 说明面板                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarScoreView:onShowHelp()
    local params = {}
    params.title = getLang("52525287")
    params.info = getLang("52525464")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return DBTerritorialWarScoreView