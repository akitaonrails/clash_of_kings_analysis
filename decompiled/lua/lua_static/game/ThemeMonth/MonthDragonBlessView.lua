local MonthDragonBlessView = class("MonthDragonBlessView", function()
    return PopupBaseView:create()
end)

function MonthDragonBlessView:ctor()
end
   

function MonthDragonBlessView:create(info)
    local view = MonthDragonBlessView.new()
    Drequire("game.ThemeMonth.MonthDragonBlessView_ui"):create(view, 0)
    if view:initView(info) then return view end
end

function MonthDragonBlessView:onEnter()

	-- self:runAction(cc.Sequence:create(cc.DelayTime:create(5),cc.CallFunc:create(function (  )
	-- 	self:closeSelf()
	-- end)))
   
end

function MonthDragonBlessView:closeSelf(  )
	-- cclog("will close self %s",debug.traceback())
	ThemeMonthControllerInst:resetTouchFlag()
	PopupViewController:call("removePopupView", self)
end

function MonthDragonBlessView:onExit()

end

function MonthDragonBlessView:mergeData(  )
	-- body
end

function MonthDragonBlessView:initView(info)

	assert(info)
	--data
	local buff_data = ThemeMonthControllerInst:getBuffsInOneTheme()
	assert(buff_data)
	assert(#buff_data == 2)

	local s_data = ThemeMonthControllerInst:getBless_Serverdata()

	dump(s_data,"s_data is ,,,")
	dump(buff_data,"buff_data is ,,,")



	-- /Users/tangwen/Documents/my_projects/cok/client/CCB/IF/Common/Common_1/Alliance vs.png
	-- /Users/tangwen/Documents/my_projects/cok/client/CCB/IF/Common/Common_1/alliance_changeFlag.png

	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")

	--ui
	local names = {"m_eff","m_icon","m_desc","m_ct"}
	local ui_arr = {}
	for i=1,#buff_data do
		local t = {}
		ui_arr[i] = t
		for _,v in ipairs(names) do
			table.insert(t,self.ui[v .. i])
		end
	end

	--[[
		"buff_des"        = "164425|164426"
        "buff_effectId"   = "1011;1012|2910"
        "buff_icon"       = "dragon_skill_3|dragon_skill_4"
        "buff_name"       = "164421|164422"
	]]

	-- 全服的玩家将在此期间受到祝福

	self.ui.m_titleTxt:setString(getLang(info.act_name))
	self.ui.m_descTxt:setString(getLang("2000807"))
	self.ui.m_timeTxt:setString(ThemeMonthControllerInst:getCurMonthDurationStr())


	local default_icon = {"Alliance vs.png","alliance_changeFlag.png"}

	-- local s = {s_data.effectObject["1011"],s_data.effectObject["2910"]}

	-- local skeys = table.keys(s_data.effectObject) 

	for i,v in ipairs(buff_data) do
		local t_ui = ui_arr[i]

		local buff_icon = v.buff_icon..".png"
		local tf = CCLoadSprite:call("getSF", buff_icon) or CCLoadSprite:call("getSF", default_icon[i])
		t_ui[2]:setSpriteFrame(tf)
		
		local buff_name = v.buff_name
		t_ui[3]:setString(getLang(buff_name))

		local buff_des = v.buff_des
		local buff_value = v.buff_value
		local buff_value_type = (v.buff_value_type == "1" and "%" or "")
		local buff_sign = (v.buff_value_type == "1" and "+" or "-")
		t_ui[4]:setString(getLang(buff_des,buff_sign..buff_value..buff_value_type))
		-- t_ui[4]:setString(getLang(buff_des,s[i]) )
		local buff_effectId = v.buff_effectId
		local buff_effectId_arr = string.split(buff_effectId,";")		
		-- if #buff_effectId_arr == 1 then
		-- 	t_ui[4]:setString(getLang(buff_des,s_data.effectObject[buff_effectId]))
		-- else
		-- 	local t = 0
		-- 	for i,v in ipairs(buff_effectId_arr) do
		-- 		t = t + (s_data.effectObject[v] and tonumber( s_data.effectObject[v]) or 0)
		-- 	end
		-- 	cclog("total t is %s",t)
		-- 	local avg = math.floor(t / (#buff_effectId_arr))
		-- 	t_ui[4]:setString(getLang(buff_des,tostring(avg)))
		-- end
	end

    registerTouchHandler(self)
    return true
end

function MonthDragonBlessView:setAnchorPointFixedPos( ret,an_p )
	local oriAnchor = ret:getAnchorPoint()
	if oriAnchor.x == an_p.x and oriAnchor.y == an_p.y then
		return
	end

	assert(ret.getContentSize,'not getContentSize func of this node')
	local curx,cury = ret:getPosition()
	local c_size = ret:getContentSize()
	
	local dx = (an_p.x - oriAnchor.x) * c_size.width
	local dy = (an_p.y - oriAnchor.y) * c_size.height
	ret:setAnchorPoint(an_p)
	ret:setPosition(cc.p(curx + dx,cury + dy))
end

function MonthDragonBlessView:onTouchBegan(x, y)
	self.touchType = 0
	if not touchInside(self.ui.m_bg, x, y) then
		dump("MonthDragonBlessView onTouchBegan")

		self.touchType = 1
		return true
	end
	return false
end

function MonthDragonBlessView:onTouchMoved(x, y)

end

function MonthDragonBlessView:onTouchEnded(x, y)
	if self.touchType == 1 and not touchInside(self.ui.m_bg, x, y) then
		-- PopupViewController:call("removePopupView", self)
		self:closeSelf()
	end
end

function MonthDragonBlessView:onCloseClick(pSender, event)
	self:closeSelf()
end


return MonthDragonBlessView