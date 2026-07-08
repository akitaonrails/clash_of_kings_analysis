--7日签到好礼界面

local ReturnActLoginCell = class("ReturnActLoginCell", function () return CCTableViewCell:new() end)
function ReturnActLoginCell:create()
    local cell = ReturnActLoginCell.new()
    Drequire("game.activity.ReturnAct.ReturnActLoginCell_ui"):create(cell, 0)
    cell:registerTouch()
    return cell
end
function ReturnActLoginCell:ctor()
    self.ctrl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()
end

function ReturnActLoginCell:refreshCell(info, idx)
  
    local function createItem(rewardData,i,dayInfo)
        if table.isNilOrEmpty(rewardData) or i > 3 then
            return
        end
        local item = Drequire("game.activity.ReturnAct.ReturnActRewardCell"):create()
        rewardData.isReward = dayInfo.isReward
        rewardData.isLogin = dayInfo.isLogin
        item:refreshCell(rewardData)
        item:setAnchorPoint(ccp(0.5, 0.5))
        self.ui["m_node"..i]:removeAllChildren()
        self.ui["m_node"..i]:addChild(item)
    end
  
    self.info = info
    self.ui.m_nodeBg1:setVisible(info.bgType == 1)
    self.ui.m_nodeBg2:setVisible(info.bgType == 2)
    if info.bgType == 1 then
       
        for i=1,3 do
            local dayInfo = self.ctrl.loginData[info.days[i] + 1]  
            self.ui["m_sprGuang"..i]:setVisible(dayInfo ~= nil and self:isLoginCanReward(dayInfo))
            self.ui["m_nodeBg1"..i]:setVisible(dayInfo ~= nil)
            self.ui["m_lbDay"..i]:setString(getLang("52247462",tonumber(dayInfo.dayNum) + 1))
            self.ui["m_node"..i]:setVisible(dayInfo ~= nil)
            if dayInfo then
                local reward = GlobalData:call("getCachedRewardData", tostring(dayInfo.rewardId))
                local rewardData = arrayToLuaTable(reward)
                createItem(rewardData[1],i,dayInfo)
            end
        end
    elseif info.bgType == 2 then
        local dayInfo = self.ctrl.loginData[info.days[1] + 1] 
        self.ui.m_lbDay:setString(getLang("52247462",tonumber(dayInfo.dayNum) + 1))
        self.ui.m_sprGuang:setVisible(self:isLoginCanReward(dayInfo) )
        local reward = GlobalData:call("getCachedRewardData", tostring(dayInfo.rewardId))
        local rewardData = arrayToLuaTable(reward)
        for i,v in ipairs(rewardData) do
            createItem(v,i,dayInfo)
        end
        self.day = tonumber(dayInfo.dayNum)
    end
end
function ReturnActLoginCell:isLoginCanReward(info)
    return info.isLogin == "1" and info.isReward == "0" 
end

function ReturnActLoginCell:onEnter(  )
   
end
function ReturnActLoginCell:onExit(  )
  
end
function ReturnActLoginCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
     self.ui.m_layerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(true)
end

function ReturnActLoginCell:onTouchBegan( x,y )
    if  self.ui.m_layerTouch:isVisible(true) and touchInside( self.ui.m_layerTouch, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false

end
function ReturnActLoginCell:onTouchEnded(x,y)
    if not self.ui.m_layerTouch:isVisible(true) and not  touchInside( self.ui.m_layerTouch, x, y) then
      return
    end
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    
    if  self.info.bgType == 1 then
        for i=1,3 do
            if self.ui["m_bgTouch"..i]:isVisible(true) and  touchInside(self.ui["m_bgTouch"..i], x, y) then
                self.day = self.info.days[i]
                break
            end
        end
    end
    if not self.day then return end
    local info = self.ctrl.loginData[self.day + 1]
    if info and self:isLoginCanReward(info) then
        self.ctrl:reqReward(1,  self.day)
    end
end
return ReturnActLoginCell