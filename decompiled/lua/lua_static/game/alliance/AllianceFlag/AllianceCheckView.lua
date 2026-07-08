-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-16 18:35:32

local AllianceCheckView = class("AllianceCheckView", PopupBaseView, 
	utils.getAutoManageClass(),utils.getExtendClass("adaptPadClass"))
local AllianceFlagMgrInst = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()

function AllianceCheckView:create(data)

	CCLoadSprite:call("doResourceByCommonIndex",205, true)
    local view = AllianceCheckView.new()
    Drequire("game.alliance.AllianceFlag.AllianceCheckView_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function AllianceCheckView:onEnter()

end

function AllianceCheckView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function AllianceCheckView:onExit()

end

function AllianceCheckView:onCleanup()
	AllianceFlagMgrInst:getChangeFlagEvent():remove(self.onChangeResp,self)
end

-- start from 1
function AllianceCheckView:onCellClick( idx,flagInfo )
	-- cclog("onCellClick %s",idx)
	if self.m_curCenterIdx == idx then
		return
	end

	self.m_curCenterIdx = idx

	self:replaceCenterFlag(idx)
	self:refreshChangeBtn(idx)
	self:setSelectd(idx)
end

function AllianceCheckView:setSelectd( idx )
	for k,v in ipairs(self.m_data) do
		local cell = self.ui.m_contentTable:cellAtIndex(k - 1)
		if cell then
			cell.ui.m_selBg:setVisible( k == idx )
		end

		v.m_curSelected = k == idx
	end
end

function AllianceCheckView:resetChangeBtn(  )
	local btnTxt = self.ui.m_btnTxt
	btnTxt:setString(getLang("115061"))
	local oriY = btnTxt.m_oriY
	if not oriY then
		oriY = btnTxt:getPositionY()
		btnTxt.m_oriY = oriY
	end


	btnTxt:setPositionY(oriY)
	self.ui.m_goldTxt:setVisible(true)
	self.ui.m_goldSpr:setVisible(true)
end

function AllianceCheckView:refreshChangeBtn( idx )
	local info = self.m_data[idx]
	local flagId = info.iconId
	local isNewFlag = AllianceFlagMgrInst:isNewFlag(flagId)

	local curr_flag = AllianceFlagMgrInst:getCurrentFlag()

	local is_the_with_cur = not not string.find(curr_flag,info.iconName)

	self:resetChangeBtn()
	if isNewFlag then
		local had_get = not AllianceFlagMgrInst:flagIsLock(info)
		self.ui.m_btnChange:setEnabled(not is_the_with_cur and had_get)
		-- cclog("refreshChangeBtn %s,%s",not is_the_with_cur, had_get)
		if not had_get then
			self.ui.m_btnTxt:setString(getLang("150299"))
			self.ui.m_btnTxt:setPositionY(10)
			self.ui.m_goldTxt:setVisible(false)
			self.ui.m_goldSpr:setVisible(false)
		else
			self.ui.m_goldTxt:setString(info.changePrice or "")
		end
	else

		self.ui.m_btnChange:setEnabled(not is_the_with_cur)
		local price_str = info.changePrice or ""
		self.ui.m_goldTxt:setString(price_str)
	end

	-- -- btn enable
	-- local curr_flag = AllianceFlagMgrInst:getCurrentFlag()
	-- local changeEnable = not string.find(curr_flag,info.iconName)
	-- self.ui.m_btnChange:setEnabled(changeEnable)

	-- -- btn price
	-- local price_str = info.changePrice or ""
	-- self.ui.m_goldTxt:setString(price_str)
end

function AllianceCheckView:attachCallbackForData( data )
	local call_func = handler(self,self.onCellClick)
	for k,v in ipairs(data) do
		v.m_callFunc = call_func
	end
end

function AllianceCheckView:replaceCenterFlag( idx )
	local info = self.m_data[idx]
	local flagId = info.iconId
	local isNewFlag = AllianceFlagMgrInst:isNewFlag(flagId)
	self.ui.m_oldFlagPic:setVisible(false)
	self.ui.m_newFlagNode:setVisible(isNewFlag)
	-- cclog("replaceCenterFlag %s %s",idx,isNewFlag)

	if self.m_oldParNode then
		self.ui.m_icon:removeChild(self.m_oldParNode,true)
		self.m_oldParNode = nil
	end

	if isNewFlag then
		self.ui.m_newFlagNode:removeAllChildren()
		AllianceFlagMgrInst:createFlagSpine(self.ui.m_newFlagNode,flagId)
		local ld = AllianceFlagMgrInst:getLocalData()
		if ld and ld[flagId] then
			local tBuff = string.splitNSep(ld[flagId].dialog or "","|;")
			-- utils.dump(tBuff,"tBuff is,,,")
			local r = {}
			for i,v in ipairs(tBuff) do
				table.insert(r,getLang(v[1],v[2]))
			end

			if info.buffHour then
				if info.buffHour == '-1' then
					self.ui.m_buffRemainTime:setString(getLang("113071",getLang("101502")))
				else
					local timeNow = utils.timeNow()
					local bufferStartTime = tonumber(info.bufferStartTime or '0') / 1000
					local bufferEndTime = bufferStartTime + tonumber(info.buffHour) * 3600
					
					if bufferEndTime > timeNow then
						local buffComp = self.m_buffComp
						if not buffComp then
							local bufftRemainTxt = self.ui.m_buffRemainTime
								buffComp = utils.attachCDForLabel(bufftRemainTxt,
									bufferEndTime - timeNow,{{func=function (  )
								-- bufftRemainTxt:setString("")
								-- self:buffTimeEnd()
							end}},nil,nil,"113071")
							self.m_buffComp = buffComp
							self:autoManageNode(buffComp)
						else
							buffComp:reset(bufferEndTime - timeNow)
						end
					else
						self.ui.m_buffRemainTime:setString("")
					end
				end
			end

			-- local s1 = getLang( ld[flagId].dialog,tBuff[1] and tBuff[1][2] or 10)
			self.ui.m_bufftxt:setString(table.concat(r,'\n'))
		end
	else

		local ld = AllianceFlagMgrInst:getLocalData()
		if ld and ld[flagId] and ld[flagId].skinname and ld[flagId].actname then
			self.ui.m_newFlagNode:setVisible(true)
			self.ui.m_newFlagNode:removeAllChildren()
			AllianceFlagMgrInst:createFlagSpine(self.ui.m_newFlagNode,info.iconId)
		else
			local iconName = info.iconName .. ".png"
			local flag = AllianceFlagPar:call("create", iconName)
			flag = tolua.cast(flag, "cc.Node")
			flag:setScale(1.5)
			self.m_oldParNode = flag
			self.ui.m_icon:addChild(flag)
		end
	end

	self.ui.m_buffNode:setVisible(isNewFlag)
end

function AllianceCheckView:buffTimeEnd(  )
	self.ui.m_buffRemainTime:setString("")
end

function AllianceCheckView:centerToFlag( flag_icon )
	-- cclog("centerToFlag %s",flag_icon)
	if string.isNilOrEmpty(flag_icon) then
		return
	end

	local idx = self:_iconToIndex(flag_icon)

	-- cclog("centerToFlag,,,, %s",idx)
	if idx then
		self:replaceCenterFlag(idx)
	end
end

function AllianceCheckView:_iconToIndex( icon )
	if string.isNilOrEmpty(icon) then
		return
	end

	local _,idx = table.find(self.m_data,function ( cur )
		return string.find(icon,cur.iconName)
	end)
	return idx
end

function AllianceCheckView:initSetFlag(  )
	local curIdx = self:_iconToIndex(AllianceFlagMgrInst:getCurrentFlag())
	-- local curIdx = self:_iconToIndex("Allance_flay.png")
	if curIdx then
		self:replaceCenterFlag(curIdx)
		self:refreshChangeBtn(curIdx)
		self:setSelectd(curIdx)
		self:setToCell(curIdx)
	else
		self.ui.m_buffNode:setVisible(false)
	end
end

function AllianceCheckView:initView(data)
	utils.dump(data,"AllianceCheckView:initView(data)")
	self.m_data = data
	self:attachCallbackForData(data)
	self.ui:setTableViewDataSource("m_contentTable", data)

	self:initSetFlag()

	self:registerTouchFuncs()


	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancle, getLang("115021"))
	self.ui.m_btnTxt:setString(getLang("115061"))
	self.ui.m_desc1:setString(getLang("9900021"))

	AllianceFlagMgrInst:getChangeFlagEvent():add(self.onChangeResp,self)

	self:adaptForPad(
	{
		{node=self.ui.m_icon,offy=80},
		{node=self.ui.m_flagList,offy=200},
		{node=self.ui.m_btnNode,offy=70},

		{node=self.ui.m_buffNode,offy=285},
	}
	,nil,
    {
    }
    )
    return true
end

function AllianceCheckView:setToCell( idx )
	local tblView = self.ui.m_contentTable
	local cs = tblView:getChildren()
	-- cclog("setToCell %s",#cs)

	local min_x = tblView:getViewSize().width - tblView:getContentSize().width
	min_x = math.min(min_x,0)
	-- cclog("setToCell,,,, %s",min_x)
	local px = math.max(math.min(-(idx - 1) * 190 + 90,0), min_x)
	cs[1]:setPositionX(px)
	tblView:scrollViewDidScroll(tblView)
	-- tblView:reloadData()
end

function AllianceCheckView:onChangeResp( res )
	GameController:call("getInstance"):call("removeWaitInterface")
	AllianceFlagMgrInst:updateFlagIconForCpp(self.m_data[self.m_curCenterIdx].iconName)
	self:closeSelf()
end

function AllianceCheckView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function AllianceCheckView:onTouchMoved(x, y)

end

function AllianceCheckView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function AllianceCheckView:onCancleClick(pSender, event)
	self:closeSelf()
end

function AllianceCheckView:onChangeClick(pSender, event)
	if not AllianceFlagMgrInst:hasChangeFlagPermission() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("115257"))
		return
	end

	if not self.m_curCenterIdx then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("105228"))
		return
	end

	AllianceFlagMgrInst:requestChange(self.m_data[self.m_curCenterIdx].iconId)
	GameController:call("getInstance"):call("showWaitInterface")
end

return AllianceCheckView