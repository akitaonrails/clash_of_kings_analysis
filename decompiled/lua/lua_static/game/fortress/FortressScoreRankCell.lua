--[[ 
    最强王国积分排行单元格
    @author: Awen
    @date: 2022-02-07
 ]]
local FortressScoreRankCell = class("FortressScoreRankCell", function() return cc.Layer:create() end)

function FortressScoreRankCell:create(info, idx)
	local cell = FortressScoreRankCell.new()
	Drequire("game.fortress.FortressScoreRankCell_ui"):create(cell)
	cell:initCell(info, idx)
	return cell
end

function FortressScoreRankCell:initCell(info, idx)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
	self:refreshCell(info, idx)
end

function FortressScoreRankCell:refreshCell(info, idx)
	self.info = info
	for i = 1, 3 do
		self.ui["m_node" .. i]:setVisible(i == info.type)
	end

	if info.type == 1 then
		self.ui.m_labelTitle:setString(getLang(info.title))
        self.ui.m_sprArrow:setRotation(info.unfold and 90 or 0)
	elseif info.type == 2 then
		if info.endTime then
			self.ui.m_labelDesc:setString(getLang(info.title) .. format_time(info.endTime - getTimeStamp()))
		else
			self.ui.m_labelDesc:setString(getLang(info.title))
		end
	elseif info.type == 3 then
		-- 排名
		self.ui.m_labelIndex:setString(info.ranking)
		local frame
		if atoi(info.ranking) <= 3 then
			frame = CCLoadSprite:call("getSF", "Commond7_5_1.png")
		else
			frame = CCLoadSprite:call("getSF", "Commond7_5_2.png")
		end
		if frame then
			self.ui.m_bgIndex:setSpriteFrame(frame)
		end
		-- 服
		if not string.isNilOrEmpty(info.serverId) then
			self.ui.m_labelServer:setString('#' .. info.serverId)
		else
			self.ui.m_labelServer:setString("")
		end
		
		-- 
		if string.isNilOrEmpty(info.uid) then
			self.ui.m_labelName:setString(info.name)

			local banner = info.banner
			if string.isNilOrEmpty(banner) then
				banner = "UN.png"
			else
				banner = banner .. ".png"
			end
			if not GlobalData:call("shared"):call("checkModelAllow","showAllFlags") then 
                banner = "COK.png"
            end
			local spr = CCLoadSprite:call("createSprite", banner)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
			self.ui.m_nodeIcon:removeAllChildren()
			self.ui.m_nodeIcon:addChild(spr)
		else
			self.ui.m_labelName:setString(string.format("(%s)%s", info.abbr, info.name))

			local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, 50)
			self.ui.m_nodeIcon:removeAllChildren()
			self.ui.m_nodeIcon:addChild(headIcon)
		end
		-- 积分
		self.ui.m_labelScore:setString(getLang("103872", CC_ITOA_K(atoi(info.score))))	--103872=积分：{0}
	end
end

function FortressScoreRankCell:onEnter()
	if self.info.endTime then
		if self.scheduler then
			self:getScheduler():unscheduleScriptEntry(self.scheduler)
		end
		self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) 
			self.ui.m_labelDesc:setString(getLang(self.info.title) .. format_time(self.info.endTime - getTimeStamp()))
		end, 1, false)
	end
end

function FortressScoreRankCell:onExit()
	if self.scheduler then
		self:getScheduler():unscheduleScriptEntry(self.scheduler)
	end
end

function FortressScoreRankCell:onTouchBegan(x, y)
    return self.info.type == 1 and isTouchInsideVis(self.ui.m_sprBg, x, y)
end

function FortressScoreRankCell:onTouchMoved(x, y)
end

function FortressScoreRankCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        if self.info.unfold then
			CCSafeNotificationCenter:postNotification("FortressScoreRankView:refresh", CCInteger:create(-1))
		else
			FortressController.getInstance():reqScoreRank(self.info.stage)
		end
    end
end

return FortressScoreRankCell