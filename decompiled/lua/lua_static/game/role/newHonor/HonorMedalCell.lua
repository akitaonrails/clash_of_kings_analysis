-- @Author: yanwei
-- @Date: 2021-01-05 16:41:24
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-05 16:41:24
-- 荣誉墙 印记cell
local HonorMedalCell = class('HonorMedalCell', CCTableViewCell)
function HonorMedalCell:create( ... )
	-- body
	local view = HonorMedalCell.new()
	CCBLoadFile('Honor_HonorMedalCell', view)
	if view:initView() then
		return view
	end
end

function HonorMedalCell:initView()
	self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
	self.m_btnSelf:setSwallowsTouches(false)
    return true
end

function HonorMedalCell:refreshCell(info, idx)
	self.m_info = info
	self.m_idx = idx
	local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
	self.m_medalInfos = medalInfos["m_myMedalInfos"]
	local isOpen = info.open
	self.m_nodeLock:setVisible(not isOpen)
	self.m_nodeUnLock:setVisible(isOpen)
	self.m_goldNode:setVisible(false)
	if isOpen then
		self.m_nodeWear:setVisible(false)
		self.m_nodeUnWear:setVisible(false)
		local medalId = info.medal
		if string.isNilOrEmpty(medalId) then
			self.m_nodeUnWear:setVisible(true)
			return
		end
		local medalInfo = self.m_medalInfos[medalId]
		if not medalInfo then
			return
		end
		self.m_nodeWear:setVisible(true)
		--icon
		local frameName = medalInfo:getProperty("icon_main")
		if (CCLoadSprite:call("getSF", frameName) == nil) then
			frameName = "medal_1.png"
		end
		local frame = CCLoadSprite:call("loadResource", frameName)
		self.m_icon:setSpriteFrame(frame)
		--name
		self.m_name:setString(medalInfo:getProperty("name"))
		--star
		local level = medalInfo:getProperty("level")
		self.m_lblStarNum:setString('X'..level)
	else
		local gold = info.gold
		if gold ~= null then
			self.m_goldNode:setVisible(true)
			self.m_lblGold:setString(gold)
		end
	end
end

function HonorMedalCell:onClickSelf()
	local isOpen = self.m_info.open
	if not isOpen then
		LuaController:flyHint("","",getLang("164560"))--164560=功能暂未开启。
		return
	end
	self.control:jumpMedalListView(self.m_idx+1)
end

function HonorMedalCell:onClickUnLock()
	-- 解锁
	-- 判断金币够不够
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo:getProperty("gold") < self.m_info.gold then
		YesNoDialog:call('gotoPayTips')
		return
	end
	-- 683167=立即解锁第{0}个印记位置？
	local view = YesNoDialog:show(getLang("683167", self.m_idx), function ()
		self.control:reqMedalUnLocking()
	end, self.m_info.gold)
	view:call("setYesText", _lang("169869")) --169869=解锁
end

return HonorMedalCell