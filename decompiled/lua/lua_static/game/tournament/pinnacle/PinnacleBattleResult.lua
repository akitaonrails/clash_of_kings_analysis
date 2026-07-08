-- @Author: yanwei
-- @Date: 2021-03-11 14:20:44
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-11 14:20:44
-- 战斗结果
local PinnacleBattleResult = class('PinnacleBattleResult', PopupBaseView)

function PinnacleBattleResult:create(info)
    local view = PinnacleBattleResult.new()
    CCBLoadFile('PinnacleBattleResult', view)
    if view:initView(info) then
        return view
    end
end

function PinnacleBattleResult:initView(info)
    if not (self:init(true, 0)) then
        return
    end
    if table.isNilOrEmpty(info) then
        return false
    end
    PopupBaseView.registerTouchFuncs(self)
    self.control = PinnacleControllerInst
    self.m_info = info
    self.m_uid = utils.getSelfUid()
    self.m_isWin = info.winUid == self.m_uid
    --  头像 名字
    self.m_text2:setString(self.control:getNameExO(info))
	self.m_headBg2:removeAllChildren()
    self.control:makeHeadO(info,self.m_headBg2)

    self.m_headBg1:removeAllChildren()
    self.control:makeHead({},self.m_headBg1,86)
    self.m_text1:setString(self.control:getNameEx({}))

	self:setCityParticleAni(self.m_isWin)
	
	self.m_lblReport:setString(getLang('623936'))-- 战报
	self.m_lblDesc:setString(getLang('52045039'))--52045039=点击屏幕退出
    return true
end

function PinnacleBattleResult:setCityParticleAni(isWin)
	self.m_nodeResultAni:removeAllChildren()
	local animationName = "deffat"
	local battle_result_par_name1 = "deffat_lizi1.plist"
	local battle_result_par_name2 = "deffat_lizi2.plist"
	local scale1 = 1
	local scale2 = 1.5

	if isWin then -- 赢了
		animationName = "victory" 
		battle_result_par_name1 = "victory_lizi1.plist"
		battle_result_par_name2 = "victory_lizi2.plist"
		scale1 = 0.7
		scale2 = 1
	end

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local battle_result_par_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name1)
	local battle_result_par_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name2)
	battle_result_par_1:setPosition(0, 0)
	battle_result_par_1:setScale(scale1)
	battle_result_par_2:setPosition(0, 0)
	battle_result_par_2:setScale(scale2)
	self.m_nodeResultAni:addChild(battle_result_par_2)

	local json = "lianmengjiesuan.json"
	local atlas = "sk_lianmengjiesuan.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, animationName, false)
			animationObj:setPosition(0, 0)
			self.m_nodeResultAni:addChild(animationObj)
		end
	end

	self.m_nodeResultAni:addChild(battle_result_par_1)
end


function PinnacleBattleResult:onTouchBegan(x, y)
    if touchInside(self.m_touchNode, x, y) then
		return false
	end
	return true
end

function PinnacleBattleResult:onTouchMoved(x, y)
    
end

function PinnacleBattleResult:onTouchEnded(x, y)
    if not touchInside(self.m_touchNode, x, y) then
		self:call('closeSelf')
	end
end

function PinnacleBattleResult:onClickReport()
    local view = Drequire('game.tournament.pinnacle.PinnacleBattleLog'):create(self.m_info, self.control)
    PopupViewController:addPopupView(view)
    self:call('closeSelf')
end

return PinnacleBattleResult