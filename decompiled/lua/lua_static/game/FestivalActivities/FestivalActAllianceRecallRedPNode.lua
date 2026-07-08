--联盟召回发红包界面
local FestivalActAllianceRecallRedPNode = class("FestivalActAllianceRecallRedPNode", function()
	return cc.Layer:create()
end)
local FestivalActAllianceRecallRedPCell = class("FestivalActAllianceRecallRedPCell", function()
    return CCTableViewCell:new() 
end)



function FestivalActAllianceRecallRedPNode:ctor(data,actId)
	
	Drequire("game.FestivalActivities.FestivalActAllianceRecallRedPNode_ui"):create(self, 0)
    self.data = data
    self.actId = actId
  
end

function FestivalActAllianceRecallRedPNode:create(data,actId)
	local node = FestivalActAllianceRecallRedPNode.new(data,actId)
	if node:initNode() then return node end
end



function FestivalActAllianceRecallRedPNode:initNode()
    self.ctrl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
   
    local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return 140,160 end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  
    self.ui:setTableViewDataSource("m_listTableView", self.data.redEnvelopes)
   
    self:registerTouch()
    --执行动画
    self:addAction()
    return true
end
function FestivalActAllianceRecallRedPNode:addAction()
    self.ui.m_nodeSendRP:stopAllActions()

    local action = cc.MoveTo:create(0.3,ccp(0,0))
    self.ui.m_nodeSendRP:runAction(action)
end
function FestivalActAllianceRecallRedPNode:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
			if not touchInside(self.ui.m_sprBg, x, y) then
                self:removeFromParent()
                return false
			 end 		
			 return true
         end
     end    
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
     self:setSwallowsTouches(true)  
  end

function FestivalActAllianceRecallRedPNode:tableCellAtIndex(tab, idx)
    local index = idx + 1

   
    local cell = FestivalActAllianceRecallRedPCell:create(self.data.redEnvelopes)
    self.data.redEnvelopes[index].reqSendRedP = self.data.reqSendRedP
    cell:refreshCell(self.data.redEnvelopes[index], self.data.isCanSend,idx)
    return cell
end


function FestivalActAllianceRecallRedPNode:onEnter()
    local function func()
        -- body
        self:removeFromParent()
    end
    
    registerScriptObserver(self, func, "FestivalActAllianceRecallRedPNode_close")
end

function FestivalActAllianceRecallRedPNode:onExit()
    unregisterScriptObserver(self, "FestivalActAllianceRecallRedPNode_close")
end



------------------------------------------------------------------------


---发红包cell
function FestivalActAllianceRecallRedPCell:create()
    local view = FestivalActAllianceRecallRedPCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActAllianceRecallRedPCell.ccbi",0,nil,true,{"onClickSend"})
    
    return view
end


function FestivalActAllianceRecallRedPCell:refreshCell(info, isCanSend,idx)
    self.data = info
    self.index = idx +1
        self.ui.m_nodeItem:removeAllChildren()
        local itemData = {quiz = true,type = 0,itemId = info.itemId,num = info.num}
	
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(itemData)
        item:setAnchorPoint(ccp(0.5,0.5))
        self.ui.m_nodeItem:addChild(item)
        self.ui.m_btnSend:setEnabled(isCanSend ==  true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSend, getLang("650495"))
end
function FestivalActAllianceRecallRedPCell:onClickSend( ... )
    -- body
    self.ui.m_btnSend:setEnabled(false)
    if self.data.reqSendRedP then
        self.data.reqSendRedP(self.index)
    end
    CCSafeNotificationCenter:postNotification("FestivalActAllianceRecallRedPNode_close")
end

return FestivalActAllianceRecallRedPNode
