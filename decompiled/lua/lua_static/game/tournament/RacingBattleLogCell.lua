local TournamentControllerInst = TournamentControllerInst
local RacingBattleLogCell = class("RacingBattleLogCell", cc.TableViewCell)

function RacingBattleLogCell:ctor()
end
   

function RacingBattleLogCell:create()
    local view = RacingBattleLogCell.new()
    Drequire("game.tournament.RacingBattleLogCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function RacingBattleLogCell:onEnter()

end

function RacingBattleLogCell:onExit()
  
end

function RacingBattleLogCell:initView()
	
    return true
end

function RacingBattleLogCell:refreshCell( info,idx,tab )
	TournamentControllerInst = tab._ctr
	self.m_info = info
	local stringTbl = TournamentControllerInst:getStringTbl()

	-- local staticTextArr = {

	-- 	{self.ui.m_text2,getLang(stringTbl.BeiShu) },
	-- 	{self.ui.m_text3,getLang(stringTbl.ChengBao) },
	-- 	{self.ui.m_text4,getLang( (info.type == "0" or info.type == "2") and stringTbl.ShengLi or stringTbl.ShiBai)},
	-- }

	-- for _,v in ipairs(staticTextArr) do
	-- 	v[1]:setString(v[2])
	-- end

	self.ui.m_text1:setString(TournamentControllerInst:getNameEx(info))
	self.ui.m_headBg:removeAllChildren()
	TournamentControllerInst:makeHead(info,self.ui.m_headBg)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_checkBtn, getLang(stringTbl.ChaKanZhanBao))


	-- self.ui.m_text8:setString(info.oLevel)
	self.ui.m_text2:setString(getLang(stringTbl.BeiShu, CC_CMDITOA(info.oCup or 0)))

	local oLevelStr = info.oLevel
	if atoi(info.oLevel) > 30 then 
		local hornorLevel = atoi(info.oLevel) - 30
		oLevelStr = getLang("160001") .. tostring(hornorLevel)
	end
	self.ui.m_text3:setString(getLang(stringTbl.ChengBao, oLevelStr))

	local tip = (info.type == "0" or info.type == "2") and stringTbl.ShengLi or stringTbl.ShiBai
	--新增字段容错
	info.deltaCoin = info.deltaCoin or ""
	if atoi(info.deltaCoin) > 0 then
		if tip == stringTbl.ShengLi then tip = stringTbl.ShengLiNew end
		if tip == stringTbl.ShiBai then tip = stringTbl.ShiBaiNew end
	end
	local deltaCup = atoi(info.deltaCup)
	local red = "<c ff2323ff>"
	local green = "<c 84e9aaff>"
	local color = deltaCup > 0 and green or red
	local final = "<s 16><c b8ac84ff>" .. getLang(tip, color .. math.abs(deltaCup) .. "<c 969185ff>", green .. info.deltaCoin .. "<c 969185ff>")
	
	local x, y = self.ui.m_text4:getPosition()
    local parent = self.ui.m_text4:getParent()
    local anchor = self.ui.m_text4:getAnchorPoint()
    local dimensions = self.ui.m_text4:getDimensions()
	
    self.richText = IFHyperlinkText:call("create", final, cc.size(400, 18), false, false)
    self.richText:setAnchorPoint(anchor)
    self.richText:setPosition(x, y)
	self.richText:ignoreAnchorPointForPosition(false)
	self.richText:setTag(6868)
	parent:removeChildByTag(6868)
	parent:addChild(self.richText)
	
	local effectTip = (info.type == "0" or info.type == "1") and stringTbl.WoFangTeXiao or stringTbl.DiFangTeXiao
	local effectFinal = " "
	if atoi(info.effectId) > 0 then
		local effectStr = TournamentControllerInst:getEffectStr(info.effectId)
		effectFinal = "<s 16><c b8ac84ff>" .. getLang(effectTip, effectStr .. "<c b8ac84ff>")
	end

	local x, y = self.ui.m_text5:getPosition()
    local parent = self.ui.m_text5:getParent()
    local anchor = self.ui.m_text5:getAnchorPoint()
    local dimensions = self.ui.m_text5:getDimensions()
	
    local richText = IFHyperlinkText:call("create", effectFinal, cc.size(400, 18), false, false)
    richText:setAnchorPoint(anchor)
    richText:setPosition(x, y)
	richText:ignoreAnchorPointForPosition(false)
	richText:setTag(8686)
	parent:removeChildByTag(8686)
	parent:addChild(richText)
end

function RacingBattleLogCell:onCheckClick(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	-- cclog("RacingBattleLogCell:onCheckClick(pSender, event)")
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	-- dict:setObject(CCString:create(4), "type")
	-- LuaController:call("openPopViewInLua", dict)
	if self.m_info.mailUid then
		if self.m_info.mailUid == "emptymail" then
			if self.m_info.type == "0" or self.m_info.type == "1" then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("173357"))
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("173358"))
			end
			return
		elseif type(self.m_info.mailUid) == 'table' then
			-- 数组
			local view = Drequire('game.tournament.pinnacle.PinnacleBattleLog'):create(self.m_info, TournamentControllerInst)
			PopupViewController:addPopupView(view)
			return
		end

		if CCCommonUtilsForLua:isFunOpenByKey("ladder_mail") then 
			local params = {
				mailId = self.m_info.mailUid,
				createTime = atoi(self.m_info.cTime) * 1000
			}

			TournamentControllerInst:requestMailNew(params)
		else
			--本地有缓存读本地缓存邮件 因为后台只存500封 通过后台很有可能看不了 同时减轻后台压力
			local mailInfo = MailController:call("getMailInfoByMailUid", self.m_info.mailUid)
			if mailInfo then
				MailController:call("showMailPopupFromAnroid", mailInfo)
			else
				TournamentControllerInst:requestMail(self.m_info.mailUid)
			end
		end
	end
end

return RacingBattleLogCell