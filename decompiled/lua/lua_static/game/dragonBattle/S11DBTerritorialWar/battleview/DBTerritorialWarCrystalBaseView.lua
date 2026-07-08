--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          水晶基地 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingView = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarBuildingView")
local DBTerritorialWarCrystalBaseView = class("DBTerritorialWarCrystalBaseView", DBTerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCrystalBaseView:create(data)
    local view = DBTerritorialWarCrystalBaseView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.DBTerritorialWarCastleView_ui"):create(view, 0)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCrystalBaseView:initView(data)
    self:activeTouchLayer()
    self.data = data
    self:setTitle(  "52525298" ) --52525298=水晶基地
    self:setOccupy( false      )
    
    self.nextCarTime = data.carriageStartTime/1000 - getTimeStamp()
    if self.nextCarTime <= 0 then 
        self:setDes(getLang("52525316"))
    else
        self:setDes(getLang("52525316").."\n"..CC_SECTOA(self.nextCarTime)) --52525316=下一批晶矿马车即将到来
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
    self.ui.m_ndes2:setString(getLang("52525463")) --52525463=无法占领
end

 --[[********************************************************************************************
 * updateTime -- 更新马车倒计时                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCrystalBaseView:updateTime()
    self.nextCarTime = self.nextCarTime - 1
    if self.nextCarTime > 0 then 
        self:setDes(getLang("52525316").."\n"..CC_SECTOA(self.nextCarTime)) --52525316=下一批晶矿马车即将到来
    else
        self:setDes(getLang("52525316"))
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
    end
    self.ui.m_ndes2:setString(getLang("52525463")) --52525463=无法占领
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCrystalBaseView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarCrystalBaseView:getInfoData()
    local data = {}
    data.title = "52525298"
    data.des   = "52525309" --52525309=水晶基地从比赛开始直至第45分钟，每隔5分钟派出3辆马车朝着不同方向进发，其中有1辆大马车携带600晶矿，2辆小马车携带200晶矿。
    return data
end

return DBTerritorialWarCrystalBaseView