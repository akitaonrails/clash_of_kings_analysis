

local  AtlantisBossRaidOverWinView = class(" AtlantisBossRaidOverWinView", 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidOverWinView:create(dungeonLevel)
    local view = AtlantisBossRaidOverWinView.new()
    Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidOverWinView_ui"):create(view, 0)
    if view:initView(dungeonLevel) then
        return view
    end
end

function AtlantisBossRaidOverWinView:initView(dungeonLevel)
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
    --显示boss
    self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    local config = RaidSystem.getInstance():getConfigById(self.ctl.raidId)
    local radiConfig = config.RaidDungeonConfig[dungeonLevel]
    local bossConfig = RaidSystem.getInstance().RaidMonsterConfig:getConfigById( radiConfig.show_res )
    -- local data = config.RaidDungeonConfig[dungeonLevel]

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_overBtn, getLang("52585062"))
    self.ui.m_name:setString(getLang(radiConfig.victory_des or bossConfig.name))

    local data = RaidSystem.getInstance().overData
    local time = tonumber(data.endTime) - tonumber(data.openTime)
    self.ui.m_time:setString(getLang("52585070", CC_SECTOA(time/1000)))

    if data.isReceive == "1" then 
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rewardTipsNode:setVisible(false)
        self.ui.m_rewardDes:setString(getLang("52585044"))
    else
        self.ui.m_rewardNode:setVisible(true)
        self.ui.m_rewardTipsNode:setVisible(true)
        local reward = GlobalData:call("getCachedRewardData", tostring(data.reward))
        local rewardData = arrayToLuaTable(reward)
        self.ui:setTableViewDataSource("m_rewardList", rewardData)
        self.ui.m_rewardTips:setString(getLang("52585073"))
    end

    self:initBoss(bossConfig)
    -- self:debugShowData(data)
    return true
end

function AtlantisBossRaidOverWinView:debugShowData(data)
    local str = "本机uid: "..PlayerInfoController:getUid().."\nplayerUID: "..data.playerUid.."\nopenTime: "..data.openTime.."\nendTime: "..data.endTime.."\nreward: "..data.reward.."\nisWin: "..data.isWin.."\nisReceive: "..data.isReceive.."\ndungeonStage: "..data.dungeonStage
    local numLabel = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(640,0))
    numLabel:setColor(cc.c3b(255, 255, 255))
    numLabel:setPosition(320, 400)
    numLabel:setAnchorPoint(0.5, 0.5)
    self:addChild(numLabel)
end

function AtlantisBossRaidOverWinView:initBoss(bossConfig)
    self.ui.m_bossNode:removeAllChildren()

    local uipara = bossConfig.ui_para
    local uiparas = string.split(uipara, "|")
    local scaleValue = tonumber(uiparas[1])
    local xy = string.split(uiparas[2], ";")
    local xvalue = tonumber(xy[1])
    local yvalue = tonumber(xy[2])

    if bossConfig.res_type == "1" then 
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local smallpackname = bossConfig.smallpackname
        local skinname = bossConfig.skinname
        local actname = 'dj'
        local atlasname = bossConfig.atlasname
        if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
            DynamicResourceController2:call("bringFront", smallpackname)
            -- 默认形象
        end
        local spine = Utils.createSpine( skinname,actname,atlasname )
        spine:setScale(tonumber(bossConfig.zoom))
        local points = string.split(bossConfig.effect_offset, ";")
        spine:setPosition(ccp( tonumber(points[1]), tonumber(points[2])))
        self.ui.m_bossNode:addChild(spine)
        spine:setScale(scaleValue)
        spine:setPosition(ccp(xvalue, yvalue))
    else 
        local smallpackname = bossConfig.smallpackname
        if not DynamicResourceController2:call("checkDynamicResource", smallpackname) then
          DynamicResourceController2:call("bringFront", smallpackname)
          -- 默认形象
        end

        local skins = string.split(bossConfig.skinconfig_daiji, ":")
        -- local idle = string.split(skins[1], ":")
        -- local skinconfig = idle[1] --bossConfig.skinconfig
        --dump( skinconfig )
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skins[1])

        avatarShow:setScale(tonumber(bossConfig.zoom))
        local points = string.split(bossConfig.effect_offset, ";")
        avatarShow:setPosition(ccp( tonumber(points[1]), tonumber(points[2])))
        self.ui.m_bossNode:addChild(avatarShow)
        avatarShow:setScale(scaleValue)
        avatarShow:setPosition(ccp(xvalue, yvalue))
    end
end

function AtlantisBossRaidOverWinView:onCloseClick()
    self:call("closeSelf")
end


return  AtlantisBossRaidOverWinView