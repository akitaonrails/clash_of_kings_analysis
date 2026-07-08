local FestivalActRedPacketNodeCell = class("FestivalActRedPacketNodeCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActRedPacketNodeCell:create()
	local cell = FestivalActRedPacketNodeCell.new()
    Drequire("game.FestivalActivities.FestivalActRedPacketNodeCell_ui"):create(cell)
    return cell	
end
	
function FestivalActRedPacketNodeCell:ctor()
	self.controller = require("game.FestivalActivities.FestivalActRedPacketCtr").getInstance()
	
end


function FestivalActRedPacketNodeCell:refreshCell(info , idx)
	self.redId = info.id
	
	self.info = info
	 self.ui.m_nodeHead:removeAllChildren()
	local sf =  CCLoadSprite:call("getSF", info.headPic)
	if sf then
		local headPic = CCLoadSprite:call("createSprite", info.headPic)
		self.ui.m_nodeHead:addChild(headPic)
	end
	self.ui.m_lbName:setString(getLang(info.name))
	self.ui.m_lbNum:setString("x"..info.itemNum)
     

   --创建道具
    self.ui.m_nodeItem:removeAllChildren()
	local itemData = {}
	itemData.type =  0
	itemData.itemId = info.itemId
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 84, nil, nil, nil, true)

 
    self.ui.m_nodeType:removeAllChildren()
	local sf =  CCLoadSprite:call("getSF", info.typePic)
	if sf then
		local typePic = CCLoadSprite:call("createSprite", info.typePic)
		self.ui.m_nodeType:addChild(typePic)
	end
	self.ui.m_lbTypeDesc:setString(getLang(info.typeDesc))
	
     self.ui.m_btnSend:setEnabled(info.state == 0)
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSend, info.state ==  0 and getLang("650495") or getLang("650501"))
end


function FestivalActRedPacketNodeCell:onClickSendBtn()

     local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	  if not playerInfo:call("isInAlliance") then
	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
	    PopupViewController:call("removeAllPopupView")
	    LuaController:call("openJoinAllianceView")
	    return
	  end
   if FunBuildController:call("getMainCityLv") < 22 then
   	 
   	    CCCommonUtilsForLua:call("flyHint", "", "", getLang("670061"))
   	    return
   end

   if self.controller.sendCount <=0 then
		 CCCommonUtilsForLua:call("flyText",  getLang("650502"))
		return
	end




	local itemName =  getLang(CCCommonUtilsForLua:call("getPropById", self.info.itemId, "name")) or ""
	
	local text = getLang("650493",getLang(self.info.name),self.info.itemNum,itemName,self.controller.sendCount)
	local function confirmFunc()		
		
		      self.ui.m_btnSend:setEnabled(false)
		      --发红包到联盟
		       local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		       local name = playerInfo:getProperty("name")
		      self.controller:reqSendRedPacket(self.redId,name)
		  
         
	end
	YesNoDialog:show(text, confirmFunc)

      -- CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_flyAction",dict) 
end







function FestivalActRedPacketNodeCell:onEnter()
  
end

function FestivalActRedPacketNodeCell:onExit()	

end







return FestivalActRedPacketNodeCell