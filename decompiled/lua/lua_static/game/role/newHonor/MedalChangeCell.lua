-- @Author: yanwei
-- @Date: 2021-03-15 11:48:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-15 11:50:05
-- 穿戴印记cell
local MedalChangeCell = class('MedalChangeCell', CCTableViewCell)
function MedalChangeCell:create( isSelf )
	-- body
	local view = MedalChangeCell.new()
	CCBLoadFile('MedalChangeCell', view)
	if view:initView(isSelf) then
		return view
	end
end

function MedalChangeCell:initView(isSelf)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
	self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_btnSelf:setSwallowsTouches(false)
	self.m_selectIdx = 1
	self.m_isSelf = isSelf
	if isSelf then
		local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
		self.m_medalInfos = medalInfos["m_myMedalInfos"]
	else
		local medalInfos = AchievementController:call("getInstance"):toTable("m_otherMedalInfos")
		self.m_medalInfos = medalInfos["m_otherMedalInfos"]
	end
    return true
end

function MedalChangeCell:refreshCell(info, idx, selectIdx)
    self.m_selectIdx = selectIdx
    self.m_info = info
    self.m_idx = idx
    self.m_nodeSelect:setVisible(idx+1 == selectIdx)
	local isOpen = info.open
	self.m_nodeLock:setVisible(not isOpen)
	self.m_nodeUnLock:setVisible(isOpen)
    if isOpen then
        self.m_nodeUnWear:setVisible(false)
        self.m_nodeWear:setVisible(false)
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
        self.m_goldNode:setVisible(false)
		local gold = info.gold
		if gold ~= null then
			self.m_goldNode:setVisible(true)
			self.m_lblGold:setString(gold)
		end
	end
end

function MedalChangeCell:onClickSelf()
    if not self.m_info.open then
        return
    end
	gNotifierCenter:trigger(Events.AchievementClickChangeCell, self.m_idx)
end

function MedalChangeCell:onClickUnLock()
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

function MedalChangeCell:onEnter()
end

function MedalChangeCell:onExit()
end

return MedalChangeCell