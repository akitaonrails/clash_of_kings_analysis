--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          时光之眼 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarBuildingView = Drequire("game.territorialWar.battleview.TerritorialWarBuildingView")
local TerritorialWarTimeEyeView = class("TerritorialWarTimeEyeView", TerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarTimeEyeView:create(data, cityIndex, cityInfoServerId)
    local view = TerritorialWarTimeEyeView.new()
	Drequire("game.territorialWar.battleview.TerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data, cityIndex, cityInfoServerId)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarTimeEyeView:initView(data, cityIndex, cityInfoServerId)
    self:activeTouchLayer()
    self.data             = data
    self.cityIndex        = cityIndex
    self.cityInfoServerId = cityInfoServerId
    local config = TerritorialWarController.getInstance():getBuildingConfig(data.buildingId)
    self:setTitle(  config.name         ) --52525306=时光之眼
    self:setOccupy( data.owner ~= nil   )

    if data.buildInfo[1].type == "200" then 
        self:setDes(    getLang("52525326") ) --52525326=您可以重置敌方古堡为中立状态，并遣返守军。
        self:setFuncButtonText(getLang("52525324")) --52525324=重置古堡
    else 
        self:setDes(    getLang("52525327") ) --52525327=您可以重置敌方水井为中立状态，并遣返守军。
        self:setFuncButtonText(getLang("52525325")) --52525325=重置水井
    end
    
    if data.owner~=nil then 
        local teamStr = "red"
        if data.campId ~= 1 then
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
    end
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarTimeEyeView:getInfoData()
    local data = {}
    if self.data.buildInfo[1].type == "200" then 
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
function TerritorialWarTimeEyeView:onFuncClick()
    local view = Drequire("game.territorialWar.battleview.reset.TerritorialWarBuildingResetView"):create(self.data, self.cityIndex, self.cityInfoServerId)
    PopupViewController:addPopupView(view)
end

return TerritorialWarTimeEyeView