
--BattleTopPanel管理的组件内容
--回合倒计时
--boss & player HP Bar

local BattleTopPanel = class("BattleTopPanel")

function BattleTopPanel:ctor(ui)
    self.ui = ui
end

function BattleTopPanel:initUI(baseinfo)
    if self.inited then return end
    self.inited = true
    --血条上的特效
	local atlasfile = "sk_xth_face.atlas"
    local jsonfile = "sk_xth_face.json"
    self.bossHpSpine = utils.createSpineAnimation(atlasfile, jsonfile)
    --dump(_animationObj)
    if self.bossHpSpine then
        self.bossHpSpine:setPositionY(120)
        self.ui.m_bossHpConNode:addChild(self.bossHpSpine)
        self.bossHpSpine:setAnimation(0, "animation", true)
    end

	local atlasfile = "sk_xtl_face.atlas"
    local jsonfile = "xtl.json"
	self.playerHpSpine = utils.createSpineAnimation(atlasfile, jsonfile)
    --dump(_animationObj)
    if self.playerHpSpine then
        self.playerHpSpine:setPositionY(120)
        self.ui.m_playerHpConNode:addChild(self.playerHpSpine)
        self.playerHpSpine:setAnimation(0, "animation", true)
    end

    --boss头像
    local bossConfig = RaidSystem.getInstance().RaidMonsterConfig:getConfigById( baseinfo.bossArray[1].monsterId )
	--dump("boss配置")
	--dump(bossConfig)
    self.ui.m_bossAvatar:removeAllChildren()
    self.ui.m_bossName:setString( getLang(bossConfig.name) )
	if bossConfig.icon ~= nil then 
		-- local spr = CCLoadSprite:createSprite(string.format("%s.png", bossConfig.icon))
		local spriteFrame = CCLoadSprite:call("getSF", string.format("%s.png", bossConfig.icon))
        if spriteFrame then 
            local clip_node = IFRoundSprite:call("createWithSpriteFrame", spriteFrame, 70*(cc.Director:getInstance():getIFWinSize().width/640.0))
            local size = spriteFrame:getRect()
            local scale = 80 / size.width
            clip_node:setScale(scale)
    
            self.ui.m_bossAvatar:addChild(clip_node)
        end
	end

    --player头像
    local info_pic = baseinfo.tArray[1].pic
	-- local info_picVer   = self.baseinfo.tArray[1].picver
	-- local info_uid      = self.baseinfo.tArray[1].uid
    -- local info_picfraId = self.baseinfo.tArray[1].picfraId
    -- local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 90)
    self.ui.m_playerAvatar:removeAllChildren()
    -- self.ui.m_playerAvatar:addChild(headIcon)
    self.ui.m_playerName:setString( baseinfo.tArray[1].name )

	if info_pic~=""then 
		local pics = string.split(info_pic, ".png")
		if #pics == 1 then 
			info_pic = info_pic..".png"
		end
		local avatar = CCLoadSprite:call("createSprite", info_pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		local avatar_clip_node = IFRoundSprite:call("createWithSpriteFrame", avatar:getSpriteFrame(), 40*(cc.Director:getInstance():getIFWinSize().width/640.0))
		self.ui.m_playerAvatar:addChild(avatar_clip_node)
		size = avatar:getSpriteFrame():getRect()
		scale = 80 / size.width
		avatar_clip_node:setScale(scale)
	end

end

function BattleTopPanel:setPlayerHP(hp, maxHp)
    local playerHpValue = tonumber(hp) / tonumber(maxHp)
	self.ui.m_playerHpTxt:setString( math.ceil(playerHpValue*100).."%" )
	self.ui.m_playerHp:setScaleX( playerHpValue )

    if self.playerHpSpine then
		local s = self.ui.m_playerHp:getContentSize()
        -- local p = ccp(self.ui.m_playerHp:getPositionX()-s.width*playerHpValue, self.ui.m_playerHp:getPositionY())
        self.playerHpSpine:setPositionX( self.ui.m_playerHp:getPositionX()-s.width*playerHpValue )
	end
end

function BattleTopPanel:setBossHP(hp, maxHp)
    local bossHpValue = tonumber(hp) / tonumber(maxHp)
	self.ui.m_bossHpTxt:setString( math.ceil(bossHpValue*100).."%" )
	self.ui.m_bossHp:setScaleX( bossHpValue )

	if self.bossHpSpine then
		local s = self.ui.m_bossHp:getContentSize()
        -- local p = ccp(self.ui.m_bossHp:getPositionX()+s.width*bossHpValue, self.ui.m_bossHp:getPositionY())
        self.bossHpSpine:setPositionX( self.ui.m_bossHp:getPositionX()+s.width*bossHpValue )
	end
end

function BattleTopPanel:setLeftTime(t)
    -- dump("战斗时间")
    -- dump(t)
    -- if self.leftTime ~= nil then return end
    self.leftTime = tonumber(t)/1000 - getTimeStamp()
    self.ui.m_leftTime:setString( CC_SECTOA(self.leftTime) )

    if self.m_entry then 
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
	self.m_entry = scheduleLuaScriptFunc(self, self.update)
end

function BattleTopPanel:update()
    if self.leftTime ~= nil and self.leftTime > 0 then 
		self.leftTime = self.leftTime -1
		self.ui.m_leftTime:setString( CC_SECTOA(self.leftTime) )
        if self.leftTime == 60 then 
            self.ui.m_leftTime:setColor(cc.c3b(230, 45, 63))
        end
	end
end

function BattleTopPanel:Destroy()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

return BattleTopPanel