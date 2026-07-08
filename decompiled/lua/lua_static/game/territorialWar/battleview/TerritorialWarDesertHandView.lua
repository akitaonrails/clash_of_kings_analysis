--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          沙漠之手 面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarBuildingView = Drequire("game.territorialWar.battleview.TerritorialWarBuildingView")
local TerritorialWarDesertHandView = class("TerritorialWarDesertHandView", TerritorialWarBuildingView)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:create(data)
    local view = TerritorialWarDesertHandView.new()
	Drequire("game.territorialWar.battleview.TerritorialWarCastleView_ui"):create(view, 1)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:initView(data)
    self:activeTouchLayer()
    self.data = data
    self:setTitle(  "52525304"          ) --52525304=沙漠之手
    self:setOccupy( data.owner ~= nil   )
    self:setDes(    getLang("52525319") ) --52525319=当前朝向

    self:updateButtonText()
    
    if data.owner ~= nil then 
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
        self:setOccupyInfo(           occupyInfo )
        self.ui.m_funcBtn:setEnabled( true       )
    else
        self.ui.m_funcBtn:setEnabled(false)
    end

    self:updateSkillTime()
end

 --[[********************************************************************************************
 * getInfoData -- 信息面板的数据 重写                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:getInfoData()
    local data = {}
    data.title = "52525304" --52525304=沙漠之手
    data.des = "52525312" --52525312=占领后可调整马车经过时的行进方向，仅占领者和盟主可操作，有30秒冷却时间。
    return data
end

 --[[********************************************************************************************
 * updateButtonText -- 根据建筑方向类型和当前朝向，改变 标题 和 按钮文本                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:updateButtonText()
    local config = TerritorialWarController.getInstance():getBuildingConfig(self.data.buildingId)
    if config.dirType ==  "1" then --西北
        if self.data.direction == "1" then  --沙漠之手 当前朝向 1 东 2 西
            self:setDesWithName(getLang("52525299")) --52525299=古堡·北
            self:setFuncButtonText(getLang("52525321")) --52525321=转向朝西
        else 
            self:setDesWithName(getLang("52525301")) --52525301=古堡·西
            self:setFuncButtonText(getLang("52525436")) --52525436=转向朝北
        end
    else --东北
        if self.data.direction == "1" then  --沙漠之手 当前朝向 1 东 2 西
            self:setDesWithName(getLang("52525300")) ----52525300=古堡·东
            self:setFuncButtonText(getLang("52525436")) --52525436=转向朝北
        else 
            self:setDesWithName(getLang("52525299")) --52525299=古堡·北
            self:setFuncButtonText(getLang("52525320")) ----52525320=转向朝东
        end
    end
    
end

 --[[********************************************************************************************
 * updateSkillTime -- 更新转向功能cd时间                                                          *
 *                                                                                             *
 *=============================================================================================]]
 function TerritorialWarDesertHandView:updateSkillTime()
    self.waitTime = math.ceil(self.data.nextUseSkillTime/1000 - getTimeStamp())
    if self.waitTime > 0 and self.waitTime ~= nil then 
        self.ui.m_funcBtn:setEnabled(false)
        self:setFuncButtonText( getLang("52525332", self.waitTime) )
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
end

 --[[********************************************************************************************
 * updateTime -- 转向功能cd时间 倒计时更新                                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:updateTime()
    self.waitTime = self.waitTime - 1
    self:setFuncButtonText(getLang("52525332", self.waitTime)) --52525332=冷却中：{0}s
    if self.waitTime <= 0 then 
        self.ui.m_funcBtn:setEnabled(true)
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
            self:updateButtonText()
        end
    end
end

 --[[********************************************************************************************
 * onFuncClick -- 改变朝向 点击之后，需要30s倒计时，并最终更新状态                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarDesertHandView:onFuncClick()
    local dir = 1
    if self.data.direction == "1" then
        dir = 2
    end
    TerritorialWarController.getInstance():changeBuildingDir(self.data.buildingId, dir, function ( tbl )
        if self.data.direction == "1" then 
            self.data.direction = "2"
        else
            self.data.direction = "1"
        end
        self.data.nextUseSkillTime = tonumber(tbl.nextUseSkillTime)
        self:updateButtonText()
        self:updateSkillTime()
    end)
end

--[[********************************************************************************************
* onExit -- onExit生命周期                                                                      *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarDesertHandView:onExit()
   if self.entry then
       unscheduleLuaScriptFunc(self.entry)
       self.entry = nil
   end
end

return TerritorialWarDesertHandView