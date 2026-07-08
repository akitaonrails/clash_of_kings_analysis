--[[ 
    装备宝石：稀世宝石
    2021.3.12   Awen
 ]]
local EquipmentGemRateDialog = class("EquipmentGemRateDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRateDialog.create()
    local view = EquipmentGemRateDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRareDialog_ui"):create(view, 0)
    view:initView()
    return view
end

function EquipmentGemRateDialog:initView()
    registerTouchHandler(self)
    if string.isNilOrEmpty(EquipmentGemController.RareId) then
        self.ui.m_labelDes1:setString(getLang("690079", EquipmentGemController.CurTimes)) --690079=累计挖掘{0}次宝石，现开启挖掘稀世宝石概率。
        self.ui.m_labelDes2:setString(getLang("690074")) --690074=暂未获取稀世宝石
    else
        self.ui.m_labelDes1:setString(getLang("690075", GlobalDataCtr.getPlayerName())) --690075=恭喜{0}领主大人获得稀世宝石一颗！
        self.ui.m_sprRare:setVisible(false)
        local itemData = {
            type = RewardTypeConfig.R_EQUIPMENT_GEM,
            value = {id = EquipmentGemController.RareId}
        }
        LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_nodeAnim, 150, nil, nil, nil, true)
        self.ui.m_nodeAnim:getChildByTag(GOODS_BG_TAG):setVisible(false)
    end

    local plist = {"xishibaoshiguang1", "xishibaoshiguang2"}
    for i,v in ipairs(plist) do
        local path = string.format("%sdresource/skinparticle/%s.plist", cc.FileUtils:getInstance():getWritablePath(), v)
        local particle = ParticleController:call("createParticleForLua", path)
        if particle then
            self.ui.m_nodeAnim:addChild(particle)
        end
    end
end

function EquipmentGemRateDialog:onCloseButtonClick()
    self:closeSelf()
end
-------------------------------------------------------------- 
function EquipmentGemRateDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function EquipmentGemRateDialog:onTouchMoved(x, y)
end

function EquipmentGemRateDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onCloseButtonClick()
    end
end

return EquipmentGemRateDialog