-- @Author:fenghaibin 
-- @Date: 2021-05-26
-- @Description: 金币献宝活动 reward node

local GoldenGiftUpNode = class("GoldenGiftUpNode", cc.TableViewCell)
function GoldenGiftUpNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenGiftUpNode.ccbi",0,nil,true)
    self:initCell()
end

function GoldenGiftUpNode:initCell()
    self:addBlingParticle(self.ui.m_parFront)
    -- self:addNodePar(self.ui.m_parBack)
end

function GoldenGiftUpNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenGift.GoldenGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenGiftUpNode:refreshCell( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end
    self.ui.m_parFront:setVisible(false)
    local itemData = clone(info.rwdTbl.data[1])
    itemData.isBling = not info.general
    local rareItem = self:getMgrIns():getCurDataMem('rareItem')
    if info.general then
        self.ui.m_lockNode:setVisible(false)
    elseif string.find(rareItem, info.rwdTbl.id) then
        self.ui.m_parFront:setVisible(true)
    end
    LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_iconNode, 75, nil, self.ui.m_pItemLabel, nil, true)
    local exchangeId = self:getMgrIns():getCurDataMem('exchangeId')
    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    -- local exchangeData = {}
    if table.isNilOrEmpty(exchangeData) then
        self.ui.m_lockNode:setVisible(false)
    end
end

function GoldenGiftUpNode:addBlingParticle(parentNode)
    parentNode:removeAllChildren()
    for i = 0, 1 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        parentNode:addChild(particle)
        particle:setScale(2)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

function GoldenGiftUpNode:addNodePar(node)
	local tmpStart = "ShowFire_"
	local tmpStart1 = "ShowFireUp_"
	local s9 = CCLoadSprite:call("createScale9Sprite","sel_general.png")
	
	local size = node:getContentSize()
	local s2 = cc.size(30 + size.width, 30 + size.height)
	s9:setPreferredSize(s2)
	s9:setPosition(cc.p(size.width/2, size.height/2))
    s9:setTag(8000)
	node:addChild(s9)
	for i = 1, 5 do
		local particle = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle:setPosition(ccp(size.width/2, -3))
        particle:setPosVar(ccp(size.width/2, 0))
        particle:setTag(8000 + i * 10 + 1)
		node:addChild(particle)

		local particle1 = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle1:setPosition(ccp(size.width/2, size.height-3))
        particle1:setPosVar(ccp(size.width/2, 0))
        particle1:setTag(8000 + i * 10 + 2)
		node:addChild(particle1)

		local particle2 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle2:setPosition(ccp(0, size.height/2))
        particle2:setPosVar(ccp(0, size.height/2))
        particle2:setTag(8000 + i * 10 + 3)
		node:addChild(particle2)

		local particle3 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle3:setPosition(ccp(size.width, size.height/2))
        particle3:setPosVar(ccp(0, size.height/2))
        particle3:setTag(8000 + i * 10 + 4)
		node:addChild(particle3)
	end
end

return GoldenGiftUpNode