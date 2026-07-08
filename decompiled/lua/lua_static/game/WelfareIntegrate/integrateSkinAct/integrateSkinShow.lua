

local integrateSkinShow = class('integrateSkinShow', PopupBaseView)

function integrateSkinShow:ctor(face_name,num,call_func,itemId)
    self.m_call_func = call_func
    self.m_face_name = face_name
    self.m_num = num
    self.m_itemId = itemId
    local viewSize = nil
    CCLoadSprite:call("loadDynamicResourceByName", "Skin_act_face")
    utils.getExtendClass( 'Template_ui' ):create(self,'integrateSkinShow.ccbi',0,viewSize,true,{'onClickBtnOK','onClickShare'})
    self:initView()
end

function integrateSkinShow:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function integrateSkinShow:initView()
    self:registerTouchFuncs()
    LogController:postEventLog("LogActivityEntrance", {actId = self:getMgrIns():getActId(), pos = 2 , TIME = getTimeStamp()})
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upButton, getLang("110031"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareButton, getLang("681499"))
    self.ui.m_title:setString(getLang("169846"))
    self.ui.m_numTxt:setString("X" .. self.m_num)
    -- face_halo_Bon
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(self.m_face_name)
    avatarShow:setScale(self:getavatarScale())
    self.ui.m_avatarRoot:addChild(avatarShow)
end

function integrateSkinShow:getavatarScale()
    -- 与策划讨论，默认值设为0.6
    local para1 = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
    return not string.isNilOrEmpty(para1) and tonumber(para1) or 0.6
end

function integrateSkinShow:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_touchNode,x,y) then
		return true
	end
	return false
end

function integrateSkinShow:onTouchMoved(x, y)

end

function integrateSkinShow:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode,x,y) then
		self:closeSelf()
	end
end

function integrateSkinShow:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function integrateSkinShow:onClickBtnOK()
    self:closeSelf()
end

function integrateSkinShow:onClickShare()
    local itemName = utils.getItemNameByItemId(self.m_itemId)
    if not string.isNilOrEmpty(itemName) then
        require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance():sendToChat(itemName,"world")
    end
    self:closeSelf()
end

function integrateSkinShow:onCleanup()
    if self.m_call_func then
        self.m_call_func()
    end
end

return integrateSkinShow