--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          勇士雕像 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
 
local TerritorialWarBuildingView = Drequire("game.territorialWar.battleview.TerritorialWarBuildingView")
local TerritorialWarWarriorStatuaryView = class("TerritorialWarWarriorStatuaryView", TerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarWarriorStatuaryView:create(data)
    local view = TerritorialWarWarriorStatuaryView.new()
	Drequire("game.territorialWar.battleview.TerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarWarriorStatuaryView:initView(data)
    self:activeTouchLayer()
    self.data = data
    self:setTitle(  "52525308"        ) --52525308=勇士雕像
    self:setOccupy( data.owner ~= nil )
    if data.effectInfo == nil then 
        self:setDes(getLang("52525334","10","10"))
    else 
        self:setDes(getLang("52525335",data.effectInfo[1].value, data.effectInfo[2].value)) --52525335=攻城减伤+{0}%\n守城减伤-{1}%
    end

    if data.owner~=nil then 
        self.ui.m_stateLabel:setVisible(true)
        self.ui.m_stateLabel:setString( getLang("52525353") ) --52525353=属性生效中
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
                            , score    = data.armyNum.."/"..data.armyMaxNum
                            }
        self:setOccupyInfo( occupyInfo )
    end
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarWarriorStatuaryView:getInfoData()
    local data = {}
    data.title = "52525308"
    data.des   = "52525315" --52525315=占领后可获得超强攻城属性，同时削弱守城属性。
    return data
end

return TerritorialWarWarriorStatuaryView