local TournamentControllerInst = TournamentControllerInst
local RacingBattle = class("RacingBattle", function()
    return PopupBaseView:create()
end)

function RacingBattle:ctor()
end
   

function RacingBattle:create(uuid,ctr)
	TournamentControllerInst = ctr
    local view = RacingBattle.new()
	self.m_uuid = uuid
    Drequire("game.tournament.RacingBattle_ui"):create(view, 0)
    if view:initView() then return view end
end
function RacingBattle:onEnter()
	TournamentControllerInst:getLadderFightEvent():add(self.onFightResp,self)
end

function RacingBattle:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingBattle:onExit()
	TournamentControllerInst:getLadderFightEvent():remove(self.onFightResp,self)
end

function RacingBattle:initView()
	local stringTbl = TournamentControllerInst:getStringTbl()
	self.ui.m_titleTxt:setString(getLang(stringTbl.ZhanDou))
	local px,py = self.ui.m_startPosNode:getPosition()
	local px1,py1 = self.ui.m_endPosNode:getPosition()
	-- self.m_startPos = cc.p(px,py)
	-- self.m_endPos = cc.p(px1,py1)

	self.m_marchAnima = utils.getMarchArmyNodeClass():create({
		startPos = cc.p(px,py),
		endPos = cc.p(px1,py1),
		startDelay = 0.5,
		endDelay = 4,
		cb = function (  )
			TournamentControllerInst:showBattleResult(self.m_info)
			self:closeSelf()
		end
	})

	self.ui.m_subNode:addChild(self.m_marchAnima)

	self:showAttackAnima()

	-- self:runAction(utils.getDelayAction(1,function (  )
	-- 	TournamentControllerInst:requestFight(self.m_uuid)
	-- end))
	-- self:registerTouchFuncs()
    return true
end

function RacingBattle:showAttackAnima(  )
	self.m_marchAnima:showAttackAnima()
end

function RacingBattle:onFightResp(tbl)
	-- 战斗结果
	self.m_info = tbl
end

-- function RacingBattle:onCloseClick(pSender, event)
-- 	self:closeSelf()
-- end

-- function RacingBattle:onTouchBegan( x,y )
-- 	if not isTouchInside(self.ui.m_bg,x,y) then
-- 		return true
-- 	end
-- 	return false
-- end

-- function RacingBattle:onTouchMoved(x, y)

-- end

-- function RacingBattle:onTouchEnded( x,y )
-- 	if not isTouchInside(self.ui.m_bg,x,y) then
-- 		self:closeSelf()
-- 	end
-- end


return RacingBattle