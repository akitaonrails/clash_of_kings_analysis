local VoidBattlefieldKingdomListCell = class("VoidBattlefieldKingdomListCell", function()
    return cc.Layer:create()
end)

VoidBattlefieldKingdomListCell.__index = VoidBattlefieldKingdomListCell

function VoidBattlefieldKingdomListCell:create(idx)
    local ret = VoidBattlefieldKingdomListCell.new()
    require("game.VoidBattlefield.VoidBattlefieldKingdomListCell_ui"):create(ret)
    return ret
end

function VoidBattlefieldKingdomListCell:refreshCell(info , idx)
    self.m_info = info
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("134104"))
    if info.isSelfServer == true then
        self.ui.m_attackBtn:setVisible(false)
    else
        self.ui.m_attackBtn:setVisible(true)
    end

    local pic = "server_1.png"
    local tbl = VoidBattlefieldController.getInstance():getServerInfo(tonumber(info.kingdomId))
    if tbl.cityIconIndex then 
        pic = string.format("server_%d.png",tbl.cityIconIndex)
    end
    local frame = CCLoadSprite:call("loadResource", pic)
    self.ui.m_icon:setSpriteFrame(frame)

    self.ui.m_lblServerName:setString(info.kingdomId)
	self.ui.m_lblKingName:setString(info.kingdomName)
    self.ui.m_soldierNumLabel:setString(getLang("4514019") .. ":" .. info.armyNum)
    
    self:setTroopNumDes()
	local maxScore = tonumber(info.maxscore) 
	self.ui.m_scoreLabel:setString(getLang("4514021") .. ":" .. info.score .. "/" .. maxScore)
    local scale = tonumber(info.score)/maxScore
    if scale > 1 then
        scale = 1
    elseif scale < 0 then
        scale = 0
    else
    end
    self.ui.m_progress:setScaleX(scale)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local particle1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/shenglijingyantiao1.plist")
    local particle2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/shenglijingyantiao2.plist")
    particle1:setPosition(cc.p(self.ui.m_progress:getContentSize().width-1,6))
    particle2:setPosition(cc.p(self.ui.m_progress:getContentSize().width,6))
    self.ui.m_progress:removeAllChildren()
    self.ui.m_progress:addChild(particle1)
    self.ui.m_progress:addChild(particle2)
    self.serverId = info.serverId
    if idx < 5 then
        local rankNum = idx + 1
        local ret = CCLoadSprite:call("getSF", "void_rank"..rankNum..".png")
        if ret then
            self.ui.m_rankBg:setVisible(true)
            self.ui.m_rankLabel:setVisible(false)
            self.ui.m_rankBg:setSpriteFrame(ret)
        end
        if idx == 0 then
            self:adBattleFireParticle()
        end
    else
        self.ui.m_rankBg:setVisible(false)
        self.ui.m_rankLabel:setVisible(true)
        self.ui.m_rankLabel:setString(tostring(idx+1))
    end
end

function VoidBattlefieldKingdomListCell:setTroopNumDes()
    local marchcount = tonumber(self.m_info.marchcount)
    local addStr = ""
    if marchcount > 0 and marchcount <=5 then
        addStr = getLang("4514025")
    elseif marchcount > 5 and marchcount <=15 then
        addStr = getLang("4514026")
    elseif marchcount > 15 and marchcount <=30 then
        addStr = getLang("4514027")
    elseif marchcount > 30 and marchcount <=50 then
        addStr = getLang("4514028")
    elseif marchcount > 50 and marchcount <=100 then
        addStr = getLang("4514029")
    elseif marchcount > 100 and marchcount <=200 then
        addStr = getLang("4514030")
    elseif marchcount > 200 then
        addStr = getLang("4514031")
    else
    end
    self.ui.m_soldierDescLabel:setString(getLang("4514020") .. ":" .. addStr)
end

function VoidBattlefieldKingdomListCell:onEnterFrame()

end

function VoidBattlefieldKingdomListCell:onEnter()
    
end

function VoidBattlefieldKingdomListCell:onExit()
    
end

function VoidBattlefieldKingdomListCell:adBattleFireParticle()
    local sp = CCLoadSprite:createSprite("BG_csm_fire.png")
    --保护
    if sp:getContentSize().width > 10 then
        local x, y = self.ui.m_bg:getPosition()
        local size = self.ui.m_bg:getContentSize()
        local bg = CCLoadSprite:call("createScale9Sprite", "BG_csm_fire.png")
        bg:setContentSize(cc.size(size.width + 36, size.height + 36))
        bg:setPosition(x, y)
        self.ui.m_fireBgNode:removeAllChildren()
        self.ui.m_fireBgNode:addChild(bg)

        local path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/CSBEffect/"
        local format = path .. "zcfire_%d"
        for index = 1, 16 do 
            if self.ui["m_fireNode" .. index] then
                local path = string.format(format , index)
                local par = ParticleController:call("createParticleForLua", path)
                self.ui["m_fireNode" .. index]:removeAllChildren()
                self.ui["m_fireNode" .. index]:addChild(par)
            end
        end
    end
end

function VoidBattlefieldKingdomListCell:onBtnAttackClick()
    local params = {}
    params.viewType = VoidBattlefieldTroopListType.inOtherCountryAtt 
    params.serverId = self.serverId
    params.attactId = self.m_info.kingdomId
	local view = Drequire("game.VoidBattlefield.VoidBattlefieldTroopListView"):create(params)
    PopupViewController:call("addPopupInView", view)
end

return VoidBattlefieldKingdomListCell