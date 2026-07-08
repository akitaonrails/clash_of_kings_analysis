local KingdomTransWarPrepareViewCell = class("KingdomTransWarPrepareViewCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function KingdomTransWarPrepareViewCell:create()
	local cell = KingdomTransWarPrepareViewCell.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomTransWarPrepareViewCell_ui"):create(cell)
    return cell	
end
	
function KingdomTransWarPrepareViewCell:ctor()
	self.controller = require("game.FestivalActivities.kingdomTrans.KingdomTransHerosViewController").getInstance()
	
end


function KingdomTransWarPrepareViewCell:refreshCell(info , idx)

	self.leftTime = info.leftTime
	self.id = info.taskId
	 self.ui.m_lbDesc:setString(info.content)
	 self.ui.m_lbTime:setVisible(not info.isUnlock)

	 self.ui.m_lbPro:setString(info.progress.."/"..info.target)
	 local progress = math.min(1,info.progress/info.target)
	 self.ui.m_barPro:setScaleX(progress)
	

     self.ui.m_lbFinish:setVisible(info.progress>=info.target)
     self.ui.m_nodeTime:setVisible(not info.isUnlock)
     self.ui.m_progressNode:setVisible(info.isUnlock)
     self.ui.m_lbLock:setVisible(not info.isUnlock)

	 --创建Item
	 local  itemData = {}
	 itemData.itemId = info.itemId
	 itemData.type = info.itemType

	 self.ui.m_nodeItem:removeAllChildren()
	 LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 50, nil, nil, nil, true)
	 self.ui.m_lbItemNum:setString(info.itemNum)
	 self.ui.m_lbItemDesc:setString(info.itemdesc)

	  self.ui.m_getButton:setEnabled(tonumber(info.itemNum) > 0)

	   
end


function KingdomTransWarPrepareViewCell:onUpdateTime(dt)
	if   self.leftTime > 0 then
		 self.leftTime =  self.leftTime - dt
		
		 self.ui.m_lbTime:setString(CC_SECTOA(self.leftTime))
	else
		 self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
          self.ui.m_lbTime:setString("")

	end
end






function KingdomTransWarPrepareViewCell:onEnter()

   self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
	end, 1, false))
   self:onUpdateTime(0)
  
end

function KingdomTransWarPrepareViewCell:onExit()	
	 if self.entry then
      self:getScheduler():unscheduleScriptEntry(self.entry)
      self.entry = nil
    end

end
function KingdomTransWarPrepareViewCell:onClickDetailBtn()

	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("350253"))
	PopupViewController:addPopupView(view)
	
end


function KingdomTransWarPrepareViewCell:onGetButtonClick()
  Dprint("onGetButtonClick----",self.id)
   self.ui.m_getButton:setEnabled(false)
   self.controller:reqWarPrepareTaskReward(self.id,2)

end







return KingdomTransWarPrepareViewCell