

local  AtlantisBossRaidBattleLose = class(" AtlantisBossRaidBattleLose", 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidBattleLose:create(dungeonLevel)
    local view = AtlantisBossRaidBattleLose.new()
    Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidBattleLose_ui"):create(view, 0)
    if view:initView(dungeonLevel) then
        return view
    end
end

function AtlantisBossRaidBattleLose:initView(dungeonLevel)
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
    --显示boss
    self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    local config = RaidSystem.getInstance():getConfigById(self.ctl.raidId)
    local data = config.RaidDungeonConfig[dungeonLevel]

    self.ui.m_des:setString(getLang(data.failed_des))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_overBtn, getLang("52585062"))

    --dump(dungeonLevel)
    local radiConfig = config.RaidDungeonConfig[dungeonLevel]
    --dump(radiConfig)
    local bossConfig = RaidSystem.getInstance().RaidMonsterConfig:getConfigById( radiConfig.show_res )
    self:initBoss(bossConfig)

    return true
end

function AtlantisBossRaidBattleLose:initBoss(bossConfig)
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

function AtlantisBossRaidBattleLose:onCloseCick()
    self:call("closeSelf")
end

return  AtlantisBossRaidBattleLose