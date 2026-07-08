local FestivalActivitiesBattlePassTaskCell = class("FestivalActivitiesBattlePassTaskCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActivitiesBattlePassTaskCell:create()
	local cell = FestivalActivitiesBattlePassTaskCell.new()
    Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassTaskCell_ui"):create(cell)
    return cell	
end
	
function FestivalActivitiesBattlePassTaskCell:ctor()
	self.controller = require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
	
end


function FestivalActivitiesBattlePassTaskCell:refreshCell(info , idx)
	   self.taskId = info.taskId
	   self.jump_type = info.jump_type
	   self.jumpTarget = info.jumpTarget

	   local title = info.type == "1" and getLang("350246") or getLang("350247")
       self.ui.m_lbDesc:setString("["..title.."] "..getLang(info.title,info.target))
	   self.ui.m_lbPro:setString(info.process.."/"..info.target)
	   local progress = tonumber(info.process)/tonumber(info.target)
	   if progress > 1 then
	   	progress = 1
	   end
	   self.ui.m_barPro:setScaleX(progress)
	   self.ui.m_lbScore:setString("X"..info.reward)
	   --self.ui.m_sprLight:setVisible(tonumber(info.process) >= tonumber(info.target) and not info.isreward)

	   self.ui.m_goButton:setVisible(tonumber(info.process) < tonumber(info.target))
       self.ui.m_btnNode:setVisible(tonumber(info.process) >= tonumber(info.target))
       self.ui.m_getButton:setEnabled(not info.isreward)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang("106228"))
       local rewardBtnTile = info.isreward == true and getLang("164236") or getLang("164234")
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, rewardBtnTile)
	   
end


function FestivalActivitiesBattlePassTaskCell:onGetButtonClick()
	   --Dprint("onGetButtonClick",self.controller.activityId,2,self.taskId)
       self.controller:reqGetTaskRewardData( self.controller.activityId, 2, self.taskId)

        local dict = CCDictionary:create()
       local pos =  self.ui.m_sprScore:convertToWorldSpace(cc.p(0,0))
      -- Dprint("pos----",pos.x,pos.y)
        dict:setObject(CCString:create(pos.x), "startX")  
        dict:setObject(CCString:create(pos.y), "startY")   


       CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_flyAction",dict) 
end


function FestivalActivitiesBattlePassTaskCell:onGoButtonClick()	
    PopupViewController:call("removeAllPopupView")
   --Dprint("onGoButtonClick---",self.jump_type,self.jumpTarget)
     CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jumpTarget)
    --ActivityController.getInstance():openActUI("57284")
end





function FestivalActivitiesBattlePassTaskCell:onEnter()
  
end

function FestivalActivitiesBattlePassTaskCell:onExit()	

end







return FestivalActivitiesBattlePassTaskCell