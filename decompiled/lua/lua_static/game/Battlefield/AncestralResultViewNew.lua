local AncestralResultViewNew = class("AncestralResultViewNew", PopupBaseView)

function AncestralResultViewNew:ctor(data)
    self.data = data
    -- dump(self.data, "AncestralResultViewNew")
    self.countdown = 30
	Drequire("game.Battlefield.AncestralResultViewNew_ui"):create(self, 1)
	self:initView()
end

function AncestralResultViewNew:initView()
    self.isWin = atoi(self.data.rank)
    
    if self:showSpine() then

    else
        if self.isWin == 1 then
            self:showWinEffect()
        else
            self:showLoseEffect()
        end
    end

    -- local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_skill")
    -- local romanData = {}

    -- local roman = 0
    -- local targetScore = 0
    
    -- for k, v in ipairs4ScatteredT(xmlData) do
    --     targetScore = targetScore + atoi(v.Bonus_points)
    --     roman = roman + 1

    --     local tmp = {
    --         ["targetScore"] = targetScore,
    --         ["maxScore"] = atoi(v.Bonus_points),
    --         ["roman"] = roman,
    --     }
        
    --     table.insert(romanData, tmp)
    -- end

    -- local function getRoman(point)
    --     local index = 0

    --     for pos, data in ipairs(romanData) do
    --         if atoi(point) < data.targetScore then
    --             index = pos
    --             break
    --         end
    --     end
    
    --     if index == 0 then index = table.getn(romanData) end

    --     return index
    -- end

    local showData = {}

    for index, team in ipairs(self.data.list or {}) do
        table.insert(showData, {["tName"] = team.name, ["index"] = index})

        for rank, user in ipairs(team.player) do
            user.rank = rank
            -- user.getRomanCb = getRoman
            table.insert(showData, user)
        end
    end

    self.ui:setTableViewDataSource("m_listView", showData)
end

function AncestralResultViewNew:showSpine()
    local json = "lianmengjiesuan.json"
	local atlas = "sk_lianmengjiesuan.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
    
    if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
        local animationName = "deffat"
        local battle_result_par_name1 = "deffat_lizi1.plist"
        local battle_result_par_name2 = "deffat_lizi2.plist"
        local scale1 = 1
        local scale2 = 1.5

        if self.isWin == 1 then -- 赢了
            animationName = "victory" 
            battle_result_par_name1 = "victory_lizi1.plist"
            battle_result_par_name2 = "victory_lizi2.plist"
            scale1 = 0.7
            scale2 = 1
        end

        local battle_result_par_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name1)
        local battle_result_par_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name2)
        battle_result_par_1:setPosition(0, 0)
        battle_result_par_1:setScale(scale1)
        battle_result_par_2:setPosition(0, 0)
        battle_result_par_2:setScale(scale2)
        self.ui.m_spineNode:addChild(battle_result_par_2)
        self.ui.m_spineNode:addChild(battle_result_par_1)
        
        local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, animationName, false)
            animationObj:setPosition(0, 0)
            self.ui.m_spineNode:addChild(animationObj)
        end
        
        return true
    else
        return false
    end
end

function AncestralResultViewNew:showWinEffect()
    self.ui.m_winNode:setVisible(true)
    self.ui.m_loseNode:setVisible(false)

    local effect1 = ParticleController:call("createParticle", "DragonBattleRewards_win_0")
	local effect2 = ParticleController:call("createParticle", "DragonBattleRewards_win_1")
	self.ui.m_winEffectNode:addChild(effect1)
	self.ui.m_winEffectNode:addChild(effect2)
end

function AncestralResultViewNew:showLoseEffect()
    self.ui.m_winNode:setVisible(false)
    self.ui.m_loseNode:setVisible(true)

    local effect = ParticleController:call("createParticle", "DragonBattleRewards_lost")
	self.ui.m_loseEffectNode:addChild(effect)
end

function AncestralResultViewNew:updateTime()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, string.format("%s(%ds)",getLang('138061'),self.countdown))	--138061=退出
	self.countdown = self.countdown - 1
	if self.countdown < 1 then
		self:onClickBtn()
	end
end

function AncestralResultViewNew:onEnter(  )
    self:updateTime()
	self.entry = self:getScheduler():scheduleScriptFunc(function (  )
		self:updateTime()
	end, 1, false)
end

function AncestralResultViewNew:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function AncestralResultViewNew:onClickBtn( )
	BattlefieldController.getInstance():reqLeaveAncestral()
	PopupViewController:call("removePopupView", self)
end

return AncestralResultViewNew