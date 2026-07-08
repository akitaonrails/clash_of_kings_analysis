--@Description: 难度选择列表cell
--@Author: HanXiaoQiang
--@Date: 2019-12-18 12:02:50
--@LastEditTime: 2019-12-18 12:02:58
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceMissionCell = class("CiviMiracleDefenceMissionCell",function() return CCTableViewCell:new() end)

local PassState2Label = {    
    [CiviMiracleConstData.MissionType.Pass] = "10300036",
    [CiviMiracleConstData.MissionType.Sign] = "10300035",
    [CiviMiracleConstData.MissionType.Unlock] = "10300034"
}

local PassState2LabelColor = {    
    [CiviMiracleConstData.MissionType.Pass] = cc.c3b(51, 204, 0),
    [CiviMiracleConstData.MissionType.Sign] = cc.c3b(204, 188, 137),
    [CiviMiracleConstData.MissionType.Unlock] = cc.c3b(188, 188, 188)
}

function CiviMiracleDefenceMissionCell:create()
    local cell = CiviMiracleDefenceMissionCell.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMissionCell_ui"):create(cell)
    cell:init()
    return cell
end

function CiviMiracleDefenceMissionCell:init()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function CiviMiracleDefenceMissionCell:refreshCell(info,idx)
    -- dump(info,"hxq info is ")  
    self.id = info.id
    self.parent = info.parent
    self.state = info.state
    self.select = info.select
    self.ui.m_scoreLabel:setString(getLang("10300032",CC_CMDITOA(info.score)))
    self.ui.m_peopleNumLabel:setString(getLang("10300033",info.power))
    self.ui.m_stateLabel:setString(getLang(PassState2Label[self.state]))
    self.ui.m_stateLabel:setColor(PassState2LabelColor[self.state])
    self.ui.m_selectBG:setVisible(self.select)
end


function CiviMiracleDefenceMissionCell:onTouchBegan(x,y)
    self.onTouch = nil
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
end

function CiviMiracleDefenceMissionCell:onTouchMoved(x,y)
    if self.onTouch then
        if ccpDistance(self.onTouch,ccp(x,y)) > 10 then
            self.onTouch = nil
        end
    end
end

function CiviMiracleDefenceMissionCell:onTouchEnded( x,y )
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 10 then        
        if not self.select and self.state <= CiviMiracleConstData.MissionType.Sign then
            self.parent:onSelectMission(self.id)
        end
    end
end


return CiviMiracleDefenceMissionCell