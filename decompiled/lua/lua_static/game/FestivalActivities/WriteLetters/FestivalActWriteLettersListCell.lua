local FestivalActWriteLettersListCell = class("FestivalActWriteLettersListCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActWriteLettersListCell:create()
	local cell = FestivalActWriteLettersListCell.new()
    Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersListCell_ui"):create(cell)
    return cell	
end
	
function FestivalActWriteLettersListCell:ctor()
	 self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	
end


function FestivalActWriteLettersListCell:refreshCell(info , idx)
    self.ui.m_sprBoxOpen:setVisible(info.status == 1)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBoxOpen, true)
    self.ui.m_sprBoxClose:setVisible(info.status == 0)
    self.ui.m_sprRed:setVisible(info.status == 0)
    ---头像
    self.ui.m_lbName:setString(info.name)
    self.ui.m_lbDesc:setString(info.title)
    --self.ui.m_lbTime:setString()
    self.ui.m_btnBackGift:setVisible(info.type ~= 1)

    self.ui.m_lbTime:setString(CCCommonUtilsForLua:call("timeStampToDate", info.createTime/1000))

    --头像
    local url = ""
    if info.picVer ~= ""  and CCCommonUtilsForLua:call("isUseCustomPic", info.picVer) then
        url = CCCommonUtilsForLua:call("getCustomPicUrl", info.uid, info.picVer)
    end
    if url == "" then
        local pic = info.pic == "" and "g044.png"  or info.pic..".png"
        if info.type == 1 then
             pic = "guide_player_icon.png"
        end
    	
        local image = CCLoadSprite:call("createSprite",pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", image, 65, true)
        self.ui.m_picNode:addChild(image)

    else
    	 local headImgNode = HFHeadImgNode:call("create")
    	 headImgNode:call("initHeadImgUrl2",self.ui.m_picNode,url , 1.0, 84, true)
    end
    self.info = info

end

function FestivalActWriteLettersListCell:onClickReturn()
      local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersWriteView"):create()

       view:setContactDefault( self.info.name, self.info.uid)
    PopupViewController:call("addPopupView", view)
    
end







function FestivalActWriteLettersListCell:onEnter()
     --registerScriptObserver(self, self.refresh, "RebateAreaGiftView_refresh")
end

function FestivalActWriteLettersListCell:onExit()	
	--registerScriptObserver(self, self.refresh, "RebateAreaGiftView_refresh")


end







return FestivalActWriteLettersListCell
