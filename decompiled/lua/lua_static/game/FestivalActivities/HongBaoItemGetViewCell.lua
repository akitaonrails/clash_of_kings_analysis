local HongBaoItemGetViewCell = class("HongBaoItemGetViewCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function HongBaoItemGetViewCell:create()
	local cell = HongBaoItemGetViewCell.new()
    Drequire("game.FestivalActivities.HongBaoItemGetViewCell_ui"):create(cell)
    return cell	
end
	
function HongBaoItemGetViewCell:ctor()
	self.controller = require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
	
end


function HongBaoItemGetViewCell:refreshCell(info ,idx)

    self.ui.m_headIconNode:removeAllChildren()
    local sf = CCLoadSprite:call("getSF",info.playerPic..".png")
    local pic = "g044.png"
    if sf then
         pic = info.playerPic..".png"   

    end
    local icon = CCLoadSprite:call("createSprite",pic)
      CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 84, true)

    self.ui.m_headIconNode:addChild(icon)


     local headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", info.playerPicver) then
        if headImgNode then
            headImgNode:call("initHeadImgUrl2", self.ui.m_headIconNode, CCCommonUtilsForLua:call("getCustomPicUrl", info.receiveUid, info.playerPicver), 1.0, 84, true)
        end
    end

    self.ui.m_nameTxt:setString(info.playerName )
    self.ui.m_goldGetTxt:setString(info.getCount)

    self.ui.m_timeTxt:setString(CCCommonUtilsForLua:call("timeStampToDate", info.time));
    

   --创建道具
     self.ui.m_nodeItem:removeAllChildren()
    
    LibaoCommonFunc.createItemInfoShow(info.item, self.ui.m_nodeItem, 78, nil, nil, nil, true)

 
 
end


function HongBaoItemGetViewCell:onClickSendBtn()
	

      -- CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_flyAction",dict) 
end







function HongBaoItemGetViewCell:onEnter()
  
end

function HongBaoItemGetViewCell:onExit()	

end







return HongBaoItemGetViewCell