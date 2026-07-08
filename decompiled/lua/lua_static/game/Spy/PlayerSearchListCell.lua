local PlayerSearchListCell = class("PlaySearchListCell", function()
    return cc.Layer:create()
end)

function PlayerSearchListCell:create(idx)
    local ret = PlayerSearchListCell.new()
    Drequire("game.Spy.PlayerSearchListCell_ui"):create(ret)
    return ret
end

function PlayerSearchListCell:refreshCell(info , idx)
	self.m_info = info
	self.m_uid = self.m_info.uid
	self.m_name = self.m_info.name
	self.m_sCb = self.m_info.sCb
	-- MyPrint("PlayerSearchListCell:refreshCell",self.m_uid,self.m_name)
	-- self.ui.m_btnLabel:setString(getLang("105260"))
	--CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("105260"))
	self.ui.m_titleLabel:setString(self.m_info.name)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

	self:refreshSelect()
end

function PlayerSearchListCell:refreshSelect( )
	local select = self.m_sCb(self.m_uid)
	self.ui.m_yesSprite:setVisible(select)
end


function PlayerSearchListCell:onTouchBegan( x,y )
	if touchInside(self.ui.m_touchNode,x , y) then 
		self.touchPoint = ccp(x, y)
		return true
	end
end

function PlayerSearchListCell:onTouchMoved( x,y )

end

function PlayerSearchListCell:onTouchEnded( x,y )
	if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(self.m_uid), "uid")
	dict:setObject(CCString:create(self.m_name), "name")
	CCSafeNotificationCenter:postNotification("playersearchlist.refresh", dict)--点击cell后向view和所有cell发信息
end

function PlayerSearchListCell:onEnter( )
	registerScriptObserver(self, self.refreshSelect, "playersearchlist.refresh2")
end

function PlayerSearchListCell:onExit( )
	unregisterScriptObserver(self, "playersearchlist.refresh2")
end

return PlayerSearchListCell