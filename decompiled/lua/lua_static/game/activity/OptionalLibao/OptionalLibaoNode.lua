-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 选项node

local OptionalLibaoNode = class("OptionalLibaoNode", function()
    return cc.Layer:create()
end)

function OptionalLibaoNode:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self, "OptionalLibaoNode.ccbi", 0, nil, true,
    {'onBtnChoose'})
    self:initNode(params)
end

function OptionalLibaoNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalLibao.OptionalLibaoMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalLibaoNode:initNode(params)
    self.m_data = params
    local curType = self.m_data.curType
    local curBoxIdx = self.m_data.curBoxIdx
    local itemIdx = self.m_data.itemIdx
    --zhaibin  做个兼容 cok 文化狂欢节使用
    self.m_mgrIns = self.m_data.mgrIns

    local localBoxData = self:getMgrIns():getLocalBoxData(curType, curBoxIdx)
    self.m_haveSetItem = false
    if not table.isNilOrEmpty(localBoxData[itemIdx]) then
        self:setItemIcon(localBoxData[itemIdx])
    elseif not table.isNilOrEmpty(self.m_data.selectData) then
        self:setItemIcon(self.m_data.selectData)
    else
        self.ui.m_bg2:setVisible(false)
    end
end

function OptionalLibaoNode:initParticle(  )
    self.ui.m_nodeLight:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/diandian.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    if particle then 
        particle:setContentSize(cc.size(99999,99999))
        self.ui.m_nodeLight:addChild(particle)
    end
end

function OptionalLibaoNode:refreshNode(idx)
    local info = self.m_data.chooseData[idx]
    -- self:setItemIcon(info)

    local curType = self.m_data.curType
    local curBoxIdx = self.m_data.curBoxIdx
    local localBoxData = self:getMgrIns():getLocalBoxData(curType, curBoxIdx)
    local itemIdx = tonumber(self.m_data.itemIdx)
    localBoxData[itemIdx] = {info[1], info[2]}
    self:getMgrIns():setLocalBoxData(curType, curBoxIdx, localBoxData, self.m_data.exchangeId)

    self:getMgrIns():getRefreshViewEvent():emit()
end

function OptionalLibaoNode:setItemIcon(info)
    local goods_icon = utils.makeGoodsIcon(info[1],info[2],nil,{"icon_kuang.png",
    90,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_icong_bg:setVisible(false)
    goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(goods_icon)
    self.ui.m_bg2:setVisible(true)
    self.m_haveSetItem = true
    self:initParticle( )
    local selInfo, idx = table.find(self.m_data.chooseData, function(cur)
        return cur[1] == info[1] and cur[2] == info[2]
    end)
    if not table.isNilOrEmpty(selInfo) then
        self.m_selIdx = idx
    end
end

function OptionalLibaoNode:onBtnChoose()
    if not self.m_data.isCanBuy then
        return 
    end
    local function callback(idx)
        local curSelectIdx = idx + 1
        self:refreshNode(curSelectIdx)
    end
    local viewHeight = 100 * #self.m_data.chooseData
    local viewSize = cc.size(350, viewHeight)
    local params = self.m_data
    params.selIdx = self.m_selIdx
    local view = Drequire('game.activity.OptionalLibao.OptionalLibaoBoxView'):create(viewSize, params, callback)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function OptionalLibaoNode:checkHaveSetItem()
    return self.m_haveSetItem
end

function OptionalLibaoNode:blinkNode()
    local function callback()
    end 
    local blink = cc.Blink:create(1, 3)
    local func = cc.CallFunc:create(callback)
    self.ui.m_bg2:stopAllActions()
    self.ui.m_bg2:runAction(cc.Sequence:create(blink, func))
end

return OptionalLibaoNode