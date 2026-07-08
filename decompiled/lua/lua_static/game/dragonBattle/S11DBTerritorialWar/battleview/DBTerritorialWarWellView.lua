--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          水井 面板                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBuildingView")
local DBTerritorialWarWellView = class("DBTerritorialWarWellView", DBTerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarWellView:create(data)
    local view = DBTerritorialWarWellView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarWellView:initView(data)
    self:activeTouchLayer()
    self.data = data
    self:setTitle(  "52525303"        ) --52525303=水井
    self:setOccupy( data.owner ~= nil )
    self:setDes(    getLang("52525317", data.occupyRewardNum) ) --52525317=驻守每分钟获取{0}晶矿

    if data.owner~=nil then 
        self:setRewardNum( data.occupyRewardNum )
        self:setProgress(  data.occupyRewardTime/1000, data.calcScoreTime/1000 )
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
                            , score    = data.armyNum.."/"..data.armyMaxNum
                        }
        self:setOccupyInfo( occupyInfo )
    end
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarWellView:getInfoData()
    local data = {}
    data.title = "52525303"
    data.des   = "52525311" --52525311=马车抵达水井后，会被扣除50晶矿的手续费交给占领方，同时停留5秒给马喂水，若抵达时水井无人占领，手续费则由系统扣除，无人获取。
    return data
end

return DBTerritorialWarWellView