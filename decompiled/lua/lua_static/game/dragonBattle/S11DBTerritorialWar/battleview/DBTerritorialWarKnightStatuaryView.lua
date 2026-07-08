--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          骑士雕像 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBuildingView")
local DBTerritorialWarKnightStatuaryView = class("DBTerritorialWarKnightStatuaryView", DBTerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarKnightStatuaryView:create(data)
    local view = DBTerritorialWarKnightStatuaryView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarKnightStatuaryView:initView(data)
    self:activeTouchLayer()
    self.data = data
    self:setTitle(  "52525307"        ) --52525307=骑士雕像
    self:setOccupy( data.owner ~= nil )
    if data.effectInfo == nil then 
        self:setDes(getLang("52525334","10","10"))--52525334=攻城伤害+{0}%\n守城伤害-{1}%
    else 
        local des = ""
        for i, v in ipairs(data.effectInfo) do
            local desc = getLang(DataController.LuaEffectController:getEffectDescStr(v.effectId))
            local value = DataController.LuaEffectController:getEffectFormatStr(v.effectId, v.value)
            if des == "" then 
                des = des .. desc .. value
            else
                des = des .. '\n' .. desc .. value
            end
        end
        self:setDes(des) 
        self.ui.m_ndes1:setPositionY(self.ui.m_ndes1:getPositionY() + 20)
    end

    if data.owner~=nil then 
        self.ui.m_stateLabel:setVisible(true)
        self.ui.m_stateLabel:setString( getLang("52525353") ) --52525353=属性生效中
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
function DBTerritorialWarKnightStatuaryView:getInfoData()
    local data = {}
    data.title = "52525307"
    data.des   = "52525315" --52525315=占领后可获得超强攻城属性，同时削弱守城属性。
    data.HorizontalAlignment = cc.TEXT_ALIGNMENT_CENTER
    return data
end

return DBTerritorialWarKnightStatuaryView