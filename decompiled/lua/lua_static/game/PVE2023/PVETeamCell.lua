local PVETeamCell = class("PVETeamCell", function()
    return CCTableViewCell:new()
end)

function PVETeamCell:create()
    local view = PVETeamCell.new()
    Drequire("game.PVE2023.PVETeamCell_ui"):create(view, 0)
    return view
end

function PVETeamCell:refreshCell(info, idx)
    self.ui.m_node:setVisible(true)
    self.ui.m_btnJoin:setVisible(false)
    if table.isNilOrEmpty(info) then
        self.ui.m_node:setVisible(false)
        return 
    end

    if info.canClone then
        self.info = info
        self.ui.m_node:setVisible(false)
        self.ui.m_btnJoin:setVisible(true)
        self.clonePlayerNum = info.clonePlayerNum
        return 
    end

    self.id = info.uid
    local isLeader = info.leaderUid ==  self.id
    
    self.info = info
    self.armyId = info.armyId
    
    self.teamId = info.teamId
    local arriveTime = tonumber(info.arriveTime or 0)
   
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", self.id, info.pic, nil, info.picVer, 60)
    self.ui.m_head:removeAllChildren()
    self.ui.m_head:addChild(headIcon)
   
    self.ui.m_spArm:setVisible(info.armyId ~= nil)
    if info.armyId then
        self.ui.m_spArm:setVisible(true)
        local picSpr = PVEDataCtl:getArmyTagIconById(info.armyId)
        local sf = utils.getSafeSpriteFrame(picSpr, "blankFrame.png")
        self.ui.m_spArm:setSpriteFrame(sf)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_spArm, 25, true)
    end
    
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
    self.ui.m_btnKick:setVisible(info.isLeaderUI and  not isLeader )
    self.ui.m_spLeader:setVisible( isLeader)
   
    self.arriveTime = arriveTime
    local text = self.info.text or "52630535"
    if arriveTime > 0 and getTimeStamp() < arriveTime then
        if not  self.entry then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
             self:onUpdateTime(dt)
             end, 1, false))
        end
        self:onUpdateTime(0)
      
    else
        self.ui.m_lbLeftTime:setString(getLang(text))
    end
    self.ui.m_lbLeftTime:setVisible(arriveTime and arriveTime>0 )
    self.ui.m_sprSelf:setVisible(myUid ==  self.id )
    self.ui.m_lbMem:setVisible(false)
    if info.roleInfo then
        self:addTouchPop(info.roleInfo)
        if atoi(info.roleInfo.clonePlayerIndex) > 0 then
            self.ui.m_lbMem:setVisible(true)
            self.ui.m_lbMem:setString(getLang("52631206") .. info.roleInfo.clonePlayerIndex)
            self.ui.m_btnKick:setVisible(false)
            self.ui.m_spLeader:setVisible(false)
        end
    end
end
function PVETeamCell:onUpdateTime(dt)
    local leftTime =  self.arriveTime - getTimeStamp()
  
    if leftTime > 0 then
        self.ui.m_lbLeftTime:setString(CC_SECTOA(leftTime))
    else
        local text = self.info.text or "52630535"
        self.ui.m_lbLeftTime:setString(getLang(text))
        if  self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end
function PVETeamCell:onEnter()
    
end
function PVETeamCell:onExit()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end
function PVETeamCell:onClickKick()
    local text = getLang("52630559")
    local function confirmFunc()
        local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
        PVEMapCtl:reqTeamKick(self.teamId, self.id)
   end
    local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)
end

function PVETeamCell:onClickJoin()
    if self.info.parentIns.yesNoViewNum > 0 then
        return
    end
    local needClonePoint = PVEDataCtl:getNeedClonePoint(self.clonePlayerNum)
    local leftClonePoint = PVEDataCtl:getLeftClonePoint(self.clonePlayerNum)
    local text = getLang("52631205", needClonePoint, leftClonePoint)
    local function confirmFunc()
        if leftClonePoint < needClonePoint then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52631208"))
        else
            local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
            PVEMapCtl:reqTeamClone()
        end
    end
    local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
    local view = YesNoDialog2.create("", text, confirmFunc)     
    self.info.parentIns.yesNoViewNum = 1 	
    PopupViewController:addPopupView(view)
end

function PVETeamCell:addTouchPop(roleInfo)
    local touchLayer = self.ui.m_node
    local function touchHandle( eventType, x, y )
        local curView = PopupViewController:call("getCurrentPopupView")
        local DESC_NODE_TAG = 1000000
        if eventType == "began" then
            if touchLayer:isVisible(true) and touchInside(touchLayer, x, y) then
                touchLayer.x = x
                touchLayer.y = y
                if curView then
                    local newPos = curView:convertToNodeSpace(cc.p(x, y))
                    local descNode = Drequire("game.PVE2023.PVERole.PVERoleDescNode"):create(roleInfo)
                    curView:addChild(descNode)
                    descNode:setTag(DESC_NODE_TAG)
                    local size = descNode:getContentSize()
                    local winSize = curView:getContentSize()
                    if newPos.x < size.width *0.5+10 then
                        newPos.x = size.width *0.5+10
                    elseif newPos.x > winSize.width - size.width *0.5-10 then
                        newPos.x = winSize.width - size.width *0.5-10
                    end
                    newPos.y = newPos.y + size.height * 0.5
                    if newPos.y > winSize.height - size.height *0.5-10 then
                        newPos.y = winSize.height - size.height *0.5-10
                    end
                    descNode:setPosition(newPos)
                    return true
                end
            end
        elseif eventType == "moved" then
            if curView:getChildByTag(DESC_NODE_TAG) and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
               curView:getChildByTag(DESC_NODE_TAG):removeFromParent()
            end
        else
            if curView:getChildByTag(DESC_NODE_TAG) then
                 curView:getChildByTag(DESC_NODE_TAG):removeFromParent()                    
            end
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

end
return PVETeamCell
