-- @Author: tangwen
-- @Desc:   丰收礼金预览界面
-- @Note:   None

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local WindmillPreview = class("WindmillPreview", PopupBaseView)

function WindmillPreview:ctor(data)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"WindmillPreview.ccbi",0,viewSize,true,{"onCloseButtonClick","onRateHelp"})
    self:initView(data)
end

function WindmillPreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WindmillPreview:initView(data)
	-- data = utils.jsonDecode( [[
	-- 	[{"para":["Empire023681#1","@4910101@"],"dialog":"9461316"},{"para":["Empire023681#1","@212734@"],"dialog":"9461316"},{"para":["Empire023681#1","@36002354@"],"dialog":"9461315"},{"para":["Empire023681#1","@212734@"],"dialog":"9461316"},{"para":["Empire023681#1","@214502@"],"dialog":"9461315"},{"para":["Empire023681#1","@212734@"],"dialog":"9461315"},{"para":["Empire023681#1","@212734@"],"dialog":"9461317"},{"para":["Empire023681#1","@36001516@"],"dialog":"9461317"},{"para":["Empire023681#1","@214502@"],"dialog":"9461317"},{"para":["Empire023681#1","@214502@"],"dialog":"9461316"}]
	-- 	]] )
	self.m_curData = data
	self:initTableView()

	self:setTableViewDataSource("m_contentTable", data)

	local staticTextArr = {
		{self.ui.m_titleTTF,getLang( "140325" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	self:registerTouchFuncs()

    return true
end

function WindmillPreview:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function WindmillPreview:onTouchMoved(x, y)

end

function WindmillPreview:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function WindmillPreview:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.Windmill.WindmillPreviewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "WindmillPreviewCell")
end

function WindmillPreview:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function WindmillPreview:onCloseButtonClick( pSender )
	self:closeSelf()
end

return WindmillPreview