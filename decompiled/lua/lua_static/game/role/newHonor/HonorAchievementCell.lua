-- @Author: yanwei
-- @Date: 2021-01-05 16:44:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-05 16:44:47
-- 荣誉墙 成就cell
local HonorAchievementCell = class('HonorAchievementCell', CCTableViewCell)
function HonorAchievementCell:create( ... )
	-- body
	local view = HonorAchievementCell.new()
	CCBLoadFile('Honor_HonorAchievementCell', view)
	if view:initView() then
		return view
	end
end

function HonorAchievementCell:initView()
    self.m_btnAchievement:setSwallowsTouches(false)
    return true
end

function HonorAchievementCell:refreshCell(info, idx)
	-- body
	self.m_info = info
	local data = info.data --series数组
	local config = info.config --page配置
	self.m_lblName:setString(getLang(config.name))
	self.m_lblDesc:setString(getLang(config.desc))
	self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", config.pic..'.png'))

	--此处做特殊处理，王国里程碑（王国任务），入口移植到此处，但行为于其他不同，虽针对此类型 type_page == 10 做特殊处理
	if self.m_info.config.type_page == "10" then 
		self:doTypeKingdomMilepost_Banner()
	else
		self:doTypeCommon_Banner()
	end
end

function HonorAchievementCell:doTypeCommon_Banner()
	local unlock = tonumber(self.m_info.config.unlock)
	self.m_open = unlock>0
	self.m_nodeOpen:setVisible(self.m_open)
	self.m_nodeClose:setVisible(not self.m_open)
	if self.m_open then
		local nowProgress = self.m_info.nowProgress
		local maxProgress = self.m_info.maxProgress
		local redNum = self.m_info.redNum
		nowProgress = math.min(maxProgress, nowProgress)
		self.m_lblProgress:setString(getLang('160022')..nowProgress..'/'..maxProgress)--160022=进度：
		self.m_redPoint:setVisible(redNum>0)
	end
end

function HonorAchievementCell:doTypeKingdomMilepost_Banner()
	local unlock = tonumber(self.m_info.config.unlock)
	self.m_open = false
	if unlock > 0 then 
		-- require("game.KingdomMilepost.KingdomMilepostController")
		self.m_open = KingdomMilepostController.getInstance():isOpenIcon()
	end
	self.m_nodeOpen:setVisible(self.m_open)
	self.m_nodeClose:setVisible(not self.m_open)
	if self.m_open then
		self.m_lblProgress:setString("")
		if KingdomMilepostController.getInstance():hasCanGetReward() then 
			self.m_info.redNum = 1
		else
			self.m_info.redNum = 0
		end
		self.m_redPoint:setVisible(self.m_info.redNum>0)
	end
end


function HonorAchievementCell:onClickAchievement()
	-- 成就
	if not self.m_open then
		LuaController:flyHint("","",getLang("164560"))--164560=功能暂未开启。
		return
	end
	dump(self.m_info)
	if self.m_info.config.type_page == "10" then 
		KingdomMilepostController.getInstance():showView()
	else
		local view = Drequire('game.role.newHonor.AchievementTask'):create(self.m_info)
		PopupViewController:addPopupInView(view)
	end
end

return HonorAchievementCell