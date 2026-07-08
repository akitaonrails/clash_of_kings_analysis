-- 联盟排行榜ui

--派生
 


local AllianceBossRankView_TopCell = class("AllianceBossRankView_TopCell", function (  )
	return cc.TableViewCell:create()
	end)



require("game.allianceBoss.AllianceBossController")
 
function AllianceBossRankView_TopCell:ctor( id, father )
	
	self.id = id
	self.father = father

	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "AllianceBossIcon"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)


	self.m_noLabel:setString(getLang("101465"))


	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			else
				self:onTouchEnded(x, y)
			end
		end

		self:addChild(tlayer)
		tlayer:setTouchEnabled(true)
		tlayer:setSwallowsTouches(false)
		tlayer:registerScriptTouchHandler(touchHandle)

		self:addChild(node)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
				elseif event == "exit" then
					self:onExit()
				end
			end
			self:registerScriptHandler(onNodeEvent)
			self:setData(self.id)
		end



		function AllianceBossRankView_TopCell:setData( id )
			 
			self.id = id
			self.m_coverSprite:setVisible(false)
			self.m_draIconNode:removeAllChildren()
			self.m_noLabel:setVisible(false)
			self.m_lightSprite:setVisible(false)


			local info = AllianceBossController.getInstance():getMyGroupInfoById(id)
			if nil == info then
				return
			end

			self.m_darNameLabel:setString(info:getName())

			local iconStr = info:getIconStr()
			local spr = CCLoadSprite:call("createSprite", iconStr)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 120, true)
			self.m_draIconNode:addChild(spr)

			if info:isOpenToday() == false then

				self.m_noLabel:setVisible(true)
				self.m_coverSprite:setVisible(true)
			end

			if self.father.curGroupId == self.id then
				self.m_lightSprite:setVisible(true)

				
			end

			

		end


function AllianceBossRankView_TopCell:onEnter(  )

	local function onIconCellTouched( ref )
		self:setData(self.id)
	end
	local handler = self:registerHandler(onIconCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "rank_group_select_change")

	self.touchlayer:setSwallowsTouches(false)
end

function AllianceBossRankView_TopCell:onExit(  )

	CCSafeNotificationCenter:unregisterScriptObserver(self, "rank_group_select_change")

end

function AllianceBossRankView_TopCell:onTouchBegan( x, y )

	--MyPrint("AllianceBossRankView_TopCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x ,y) then
		return true
	end
	return false
end

function AllianceBossRankView_TopCell:onTouchEnded( x, y )

	 
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	if self.father.curGroupId == self.id then
		return
	end
	self.father.curGroupId = self.id
	CCSafeNotificationCenter:call("postNotification", "rank_group_select_change")
	--tab group id
	self.father:refresh()
	--CCSafeNotificationCenter:call("postNotification", "allianceBoss_rank_flush")
end
--tabview_cell
return AllianceBossRankView_TopCell
