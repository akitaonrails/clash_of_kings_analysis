--[[ 
    装备宝石：精炼宝石结果
    2021.3.12   Awen
 ]]
local EquipmentGemRefineResultDialog = class("EquipmentGemRefineResultDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineResultDialog:create(data)
    local view = EquipmentGemRefineResultDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRefineResultDialog_ui"):create(view, 0)
    view:initView(data)
    return view
end
 
function EquipmentGemRefineResultDialog:initView(data)
    self.data = data
    local fileUtils = cc.FileUtils:getInstance()
    if data.refineSuccess == "1" then   -- 成功
        self.ui.m_nodeSuccess:setVisible(true)
        self.ui.m_nodeFail:setVisible(false)

        self.ui.m_labelTitle:setString(getLang("52132224")) --52132224=精炼成功！
        self.ui.m_labelTitle:setColor(cc.c3b(251,235,187))
        -- self.ui.m_labelDesc:setString(getLang("52132225"))  --52132225=精诚所至金石为开，恭喜您精炼成功！

        --local frame = CCLoadSprite:call("getSF", "gemrefine_12.png")
        local frame = CCLoadSprite:call("getSF", "jinlian_chenggong.png")
        if frame then
            self.ui.m_bgIcon:setSpriteFrame(frame)
            self.ui.m_bgIcon:setPosition(ccp(20, 60))
        end
        local plistPath = string.format("%sdresource/skinparticle/bsjlchenggong_lizi1.plist", fileUtils:getWritablePath())
        local particle1 = ParticleController:call("createParticleForLua", plistPath)
        if particle1 then
            self.ui.m_nodeAnim:addChild(particle1)
        end
        plistPath = string.format("%sdresource/skinparticle/bsjlchenggong_lizi2.plist", fileUtils:getWritablePath())
        local particle2 = ParticleController:call("createParticleForLua", plistPath)
        if particle2 then
            self.ui.m_nodeAnim:addChild(particle2)
        end

        self.ui.m_labelName:setString(getLang(data.getGem.name))
        local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", data.getGem.icon))
        CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 120)
        self.ui.m_nodeAnim:addChild(iconSpr)
        iconSpr:setScale(1.2)
        self.ui.m_success:setVisible(true)
        self.ui.m_failed:setVisible(false)
        self.ui.node_tip:setVisible(false)
    else
        self.ui.node_tip:setVisible(true)
        self.ui.m_nodeSuccess:setVisible(false)
        self.ui.m_nodeFail:setVisible(true)
        self.ui.m_success:setVisible(false)
        self.ui.m_failed:setVisible(false)
        self.ui.m_labelTitle:setString(getLang("52132222")) --52132222=精炼失败
        self.ui.m_labelDesc:setString(getLang("52132223"))  --52132223=本次精炼失败，您将获得以下物品
        self.ui.m_labelTitle:setColor(cc.c3b(222,222,222))

        --local frame = CCLoadSprite:call("getSF", "gemrefine_11.png")
        local frame = CCLoadSprite:call("getSF", "jinglian_shibai.png")
        if frame then
            self.ui.m_bgIcon:setSpriteFrame(frame)
        end

        local plistPath = string.format("%sdresource/skinparticle/ani3_lose_lizi.plist", fileUtils:getWritablePath())
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_nodeAnim:addChild(particle)
        end

        local fo_gem_refine_effect = isFunOpenByKey("gem_refine_effect")
        for index = 1, 2 do
            local value = data.backResult[index].value
            if value then
                local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",value.itemId,"icon")
                local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", iconName))
                if iconFrame then
                    self.ui["m_sprItem" .. index]:setSpriteFrame(iconFrame)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui["m_sprItem" .. index], 42)
                end

                local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",value.itemId,"name")
                self.ui["m_labelItemName" .. index]:setString(getLang(iconName))

                local origin = atoi(value.origin)
                if fo_gem_refine_effect and origin > 0 then
                    self.ui["m_labelItemCnt" .. index]:setString(string.format("+%d", origin))
                    self.ui["m_labelItemAdd" .. index]:setString(string.format("+%d", atoi(value.rewardAdd) - origin))
                else
                    self.ui["m_labelItemCnt" .. index]:setString(string.format("+%s", value.rewardAdd))
                end
            end
        end
    end
end

function EquipmentGemRefineResultDialog:onClickBtnShare()
    self.ui.m_sprYes:setVisible(not self.ui.m_sprYes:isVisible())
end
 
function EquipmentGemRefineResultDialog:onClickBtn()
    if self.data then
        if self.data.refineSuccess == "1" and self.ui.m_sprYes:isVisible() then
            local name = ""
            if self.data.getGem then
                name = CCCommonUtilsForLua:call("getPropByIdGroup","gem",self.data.getGem.id,"name")
            end
            -- 52132232=我刚刚在精炼工坊成功的精炼出了{0}
            local text = getLang("52132232", getLang(name))
            ChatController:call("sendCountryOldChatFromStandalone", 1, 0, text, "", "", "") -- 发送到联盟频道
        end

        if self.data.backResult then
            createTableFlyReward(self.data.backResult)
            CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update")
        end
    end
 
    self:closeSelf()
end
 
return EquipmentGemRefineResultDialog 