--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          古堡建筑 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarBuildingView = Drequire("game.territorialWar.battleview.TerritorialWarBuildingView")
local TerritorialWarCastleView = class("TerritorialWarCastleView", TerritorialWarBuildingView) 

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCastleView:create(data)
    local view = TerritorialWarCastleView.new()
	Drequire("game.territorialWar.battleview.TerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCastleView:initView(data)
    self:activeTouchLayer()
    self.data = data

    local config = TerritorialWarController.getInstance():getBuildingConfig(data.buildingId)
    if config ~= nil then
        self:setTitle(config.name)
	end

    self:setOccupy( data.owner ~= nil                         )
    self:setDes(    getLang("52525317", data.occupyRewardNum) ) --52525317=驻守每分钟获取{0}晶矿

    if data.owner ~= nil then 
        self:setRewardNum( data.occupyRewardNum                                )
        self:setProgress(  data.occupyRewardTime/1000, data.calcScoreTime/1000 )
        local teamStr = "red"
        if data.campId ~= 1 then
            teamStr = "blue"
        end
        local occupyInfo = {  team     = teamStr
                            , pic      = data.owner.pic
                            , uid      = data.owner.uid
                            , picVer   = data.owner.picVer
                            , picfraId = data.owner.picfraId
                            , score    = data.armyNum.."/"..data.armyMaxNum
                            , userName = string.join("", data.owner.name, "(", data.owner.abbr, ")#", data.owner.serverId)
                        }
        self:setOccupyInfo( occupyInfo )
    end
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCastleView:getInfoData()
    local config = TerritorialWarController.getInstance():getBuildingConfig(self.data.buildingId)
	
    local data = {}
    if config ~= nil then
		data.title = config.name
	end
    
    data.des = "52525310" --52525310=马车抵达古堡后，会将剩余的晶矿交给占领方，若抵达时古堡无人占领，晶矿则被遗弃，无人获取。
    return data
end

return TerritorialWarCastleView