--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          时光之眼 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBuildingView")
local DBTerritorialWarTimeEyeView = class("DBTerritorialWarTimeEyeView", DBTerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarTimeEyeView:create(data, cityIndex, cityInfoServerId)
    local view = DBTerritorialWarTimeEyeView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data, cityIndex, cityInfoServerId)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarTimeEyeView:initView(data, cityIndex, cityInfoServerId)
    self:activeTouchLayer()
    self.data             = data
    self.cityIndex        = cityIndex
    self.cityInfoServerId = cityInfoServerId
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(data.buildingId)
    self:setTitle(  config.name         ) --52525306=时光之眼
    self:setOccupy( data.owner ~= nil   )

    local btnDialogId = ""
    if data.buildInfo[1].type == tostring(WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE) then 
        self:setDes(    getLang("52525326") ) --52525326=您可以重置敌方古堡为中立状态，并遣返守军。
        btnDialogId = "52525324"--52525324=重置古堡
    else 
        self:setDes(    getLang("52525327") ) --52525327=您可以重置敌方水井为中立状态，并遣返守军。
        btnDialogId = "52525325" --52525325=重置水井
    end
    self:setFuncButtonText(getLang(btnDialogId)) 
    if data.owner~=nil then 
        local teamStr = "red"
        if data.campId ~= tonumber(DBTerritorialWarController.CampType.RED) then
            teamStr = "blue"
        end
        local occupyInfo = {  team     = teamStr
                            , pic      = data.owner.pic
                            , uid      = data.owner.uid
                            , picVer   = data.owner.picVer
                            , picfraId = data.owner.picfraId
                            , userName = string.join("", data.owner.name, "(", data.owner.abbr, ")#", data.owner.serverId)
                            , score    = data.armyNum .. "/" .. data.armyMaxNum
                        }
        self:setOccupyInfo( occupyInfo )
        self.ui.m_funcBtn:setEnabled(true)
    else
        self.ui.m_funcBtn:setEnabled(false)
    end

    self.ui.m_funcBtn:setVisible(not GlobalData:call("shared"):getProperty("obing"))
    self.ui.m_buildingLogBtn:setVisible(true)--GlobalData:call("shared"):getProperty("obing")
    self:setBuildingLog(false)
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarTimeEyeView:getInfoData()
    local data = {}
    if self.data.buildInfo[1].type == tostring(WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE) then 
        data.title = "52525305"
        data.des   = "52525313" --52525313=占领后可重置敌方古堡为中立状态并遣返守军，仅占领者和盟主可操作，有300秒冷却时间。
    else
        data.title = "52525306"
        data.des   = "52525314" --52525314=占领后可重置敌方水井为中立状态并遣返守军，仅占领者和盟主可操作，有300秒冷却时间。
    end
    return data
end

 --[[********************************************************************************************
 * onFuncClick -- 重置古堡                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarTimeEyeView:onFuncClick()
    local view = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.reset.DBTerritorialWarBuildingResetView"):create(self.data, self.cityIndex, self.cityInfoServerId)
    PopupViewController:addPopupView(view)
end

--[[********************************************************************************************
* onBuildingLogClick -- 获取建筑记录                                                           *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarTimeEyeView:onBuildingLogClick()
    local showLogState = not self.buildingLogState
    self:setBuildingLog(showLogState)
    if not showLogState then return end

    DBTerritorialWarController:getInstance():reqOneBuildingLog(
        self.data.buildingId, 
        function(tbl)
            local state = tbl.buildingLog and #tbl.buildingLog > 0
            self.ui.m_list:setVisible(state)
            self.ui.m_ndesLog:setVisible(not state)
            if state then
                self.ui:setTableViewDataSource("m_list", tbl.buildingLog)
            end
        end)
end

return DBTerritorialWarTimeEyeView