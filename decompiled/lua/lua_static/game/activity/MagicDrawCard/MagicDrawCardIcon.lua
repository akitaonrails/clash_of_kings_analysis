-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-19 15:14:15
local MagicDrawCardIcon = class("MagicDrawCardIcon", cc.Node)

function MagicDrawCardIcon:ctor(leftTime)
    self:initView(leftTime)
end

function MagicDrawCardIcon:onCleanup(  )
    cclog("MagicDrawCardIcon:onCleanup,,,")
    self:getMgrIns():getRedDotMgrIns():getRedDotChangeEvent():remove(self.onRedDotChange,self)
end

function MagicDrawCardIcon:initView(leftTime)
    CCLoadSprite:call("loadDynamicResourceByName", "MagicDrawCard_face")
	local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/RechargeLegendMaiShou.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        dump("RechargeLegendMaiShou loadccb error")
        return false
    end

    self:addChild(ccbNode)

    local sf,def = utils.getSafeSprite("mag_ca11.png","blankFrame.png")
    self:addChild(sf)

    if def then
        return
    end

    self.m_txt1:setPositionY(-55)
    utils.attachBgToLabel(self.m_txt1)

    local btn = utils.makeControlBtn({nil,sf:getContentSize()},handler(self,self.onIconClick))
    self:addChild(btn)

    local cdComp
    cdComp = utils.attachCDForLabel(self.m_txt1,leftTime,{{func=function (  )
        self:setVisible(false)
    end}})

    self:makeParticle()
    self:makeRedDot()

    self:getMgrIns():getRedDotMgrIns():getRedDotChangeEvent():add(self.onRedDotChange,self)

    self:registerScriptHandler(function ( event )
        if event == "cleanup" then
            self:onCleanup()
        end
    end)


    self:getMgrIns():getRedDotCount()
    return true
end

function MagicDrawCardIcon:onRedDotChange( red_tbl )
    if red_tbl.redDotGroup == self:getMgrIns():getRedDotMgrIns():getRedDotGroup() then
        local total_count = red_tbl.totalCount
        if self.m_redDotNode then
            self.m_redDotNode:setVisible(total_count > 0)
            self.m_redDotNode:setDotNum(total_count)
        end
    end
end

function MagicDrawCardIcon:getMgrIns(  )
    return require("game.activity.MagicDrawCard.MagicDrawCardMgr").getInstance()
end

function MagicDrawCardIcon:onIconClick(  )
    local mgrIns = require("game.activity.MagicDrawCard.MagicDrawCardMgr").getInstance()
    mgrIns:requestInfo()
end

function MagicDrawCardIcon:makeParticle(  )
    for index = 1, 2 do
        local pName = string.format("QueueGlow_%d", index)
        local particle = ParticleController:call("createParticle", pName)
        self:addChild(particle)
    end
end

function MagicDrawCardIcon:makeRedDot(  )
    local tn = utils.getExtendClass("redDot"):create()
    tn:setVisible(false)
    tn:setDotNum(1)
    self:addChild(tn)
    tn:setPosition(cc.p(25,13))
    self.m_redDotNode = tn
end

return MagicDrawCardIcon