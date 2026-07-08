--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          马车 面板                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBuildingView")
local DBTerritorialWarCarriageView = class("DBTerritorialWarCarriageView", DBTerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCarriageView:create(data, carriageInfo)
    local view = DBTerritorialWarCarriageView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data, carriageInfo)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCarriageView:initView(data, carriageInfo)
    self:activeTouchLayer()
    self.data = data
    self.carriageInfo = carriageInfo
    local did = self.carriageInfo.isBig and "53139890" or "53139889"
    self:setTitle(did)
    self:setOccupy( data.owner ~= nil )
    self:setCarriageDesc(data)

    if data.owner~=nil then 
        -- self:setRewardNum( data.occupyRewardNum )
        -- self:setProgress(  data.occupyRewardTime/1000, data.calcScoreTime/1000 )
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
function DBTerritorialWarCarriageView:getInfoData()
    local data = {}
    local name,desc = DBTerritorialWarController:getInstance():getCarriageNameAndDesc(self.carriageInfo.isBig)
    data.title = name
    data.des   = desc
    return data
end

function DBTerritorialWarCarriageView:setCarriageDesc(data)
    self.ui.m_carrNode:setVisible(true)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceId = playerInfo:call("getAllianceId")
    local addCrystalValue,total,list = self:getAddCrystalValue(data, allianceId)
    self:setDes("")
    local str = data.crystalValue.."/"..total
    self.ui.m_lbCarDesc2:setString(str)
    local startPosX = self.ui.m_lbCarDesc1:getPositionX()
    local width1 = self.ui.m_lbCarDesc1:getContentSize().width
	local width2 = self.ui.m_lbCarDesc2:getContentSize().width
	local posX = startPosX + width1 + 5
    self.ui.m_lbCarDesc2:setPositionX(posX)
    posX = posX + width2 + 5
    self.ui.m_crystalIcon:setPositionX(posX)

    -- progress
    local totalWidth = self.ui.m_bar3:getContentSize().width
    local blueNum = list[DBTerritorialWarController.CampType.BLUE] or 0
    local redNum = list[DBTerritorialWarController.CampType.RED] or 0
    local barBlueWidth = blueNum/total*totalWidth
    local barRedWidth = redNum/total*totalWidth
    local blueProgress = math.ceil(blueNum/total*100)
    local redProgress = math.ceil(redNum/total*100)
    if blueProgress > 5 then
        self.ui.m_lbNum1:setString(string.format("%.f", blueProgress) .. "%")
    end
    if redProgress > 5 then
        self.ui.m_lbNum2:setString(string.format("%.f", redProgress) .. "%")
    end
    local leftProgress = 100-blueProgress-redProgress
    if leftProgress > 5 then
        self.ui.m_lbNum3:setString(string.format("%.f", leftProgress) .. "%")
    end
    local redWidth = (blueNum+redNum)/total*totalWidth
    self.ui.m_bar1:setPreferredSize(cc.size(barBlueWidth, self.ui.m_bar1:getContentSize().height))
    self.ui.m_bar2:setPreferredSize(cc.size(redWidth, self.ui.m_bar2:getContentSize().height))
    self.ui.m_bar1:setVisible(barBlueWidth > 0)
    self.ui.m_bar2:setVisible(barRedWidth > 0)
    local startPosX = self.ui.m_bar3:getPositionX()
    self.ui.m_lbNum1:setPositionX(startPosX+barBlueWidth/2)
    self.ui.m_lbNum2:setPositionX(startPosX+barBlueWidth+barRedWidth/2)
    local posX = startPosX + redWidth+(totalWidth-redWidth)/2
    self.ui.m_lbNum3:setPositionX(posX)
end

function DBTerritorialWarCarriageView:getAddCrystalValue(data, allianceId)
    local _num = 0
    local total = 0
    local temp = {}
    local addCrystalValue = data.occupyAddCrystalValue and data.occupyAddCrystalValue[allianceId] or 0
    for _, v in pairs(data.occupyAddCrystalValue or {}) do
        local num = atoi(v.crystalValue)
        if v.allianceId == allianceId then
            _num = num
        end
        temp[v.campId] = num
        total = total + num
    end
    total = total + atoi(data.crystalValue)
    return _num,total,temp
end

return DBTerritorialWarCarriageView