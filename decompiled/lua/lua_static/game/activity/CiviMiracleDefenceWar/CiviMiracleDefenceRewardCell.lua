--@Description: 奖励预览列表Cell
--@Author: HanXiaoQiang
--@Date: 2019-12-23 11:12:51
--@LastEditTime: 2019-12-23 17:48:27
--@LastEditors: HanXiaoQiang
local CiviMiracleDefenceRewardCell = class("CiviMiracleDefenceRewardCell",function ( )
    return CCTableViewCell:new()
end)

local CellRewardHeight = 70

function CiviMiracleDefenceRewardCell:create( )
   local cell = CiviMiracleDefenceRewardCell.new()
   Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceRewardCell_ui"):create(cell)
   cell:init()
   return cell
end

function CiviMiracleDefenceRewardCell:init()
    self.ui.m_rewardNode:setVisible(false)
    self.ui.m_rewardNode:removeAllChildren()
    self.ctl = DataController.CiviMiracleDefenceController
end

function CiviMiracleDefenceRewardCell:refreshCell(info, idx)
    -- dump(info,"hxq info is ")
    self.index = idx + 1
    self.info = info
    self.parent = info.parent
    self.ui.m_scoreNode:setVisible(info.isOpen)
    self.ui.m_personalTxt:setString( getLang("10300010",info.personal_score))
    self.ui.m_allianceTxt:setString(getLang("10300011",info.alliance_score))
    self.ui.m_titleLabel:setString(getLang(info.name,info.level))
    local havePass = atoi(info.personal_score) <= self.ctl:getPersonalScore() and atoi(info.alliance_score) <= self.ctl:getAllianceScore()
    self.ui.m_sprUnlock:setVisible(not havePass)
    self.ui.m_sprPass:setVisible(havePass)
    if info.isOpen then
        self.ui.m_rewardNode:removeAllChildren()
        self.ui.m_rewardNode:setVisible(true)
        local rewards = GlobalData:call("getCachedRewardData", info.reward)
        rewards = arrayToLuaTable(rewards)        
        local offset_y = 0
        for k,v in pairs(rewards) do
            offset_y = offset_y - CellRewardHeight
            local node = self:createRewardNode(v)
            node:setPosition(ccp(0,offset_y))
            self.ui.m_rewardNode:addChild(node)            
        end
        self.ui.m_arrowSp:setRotation(90)
        self.ui.m_titleNode:setPositionY(0-offset_y)
        self.ui.m_rewardNode:setPositionY(0-offset_y)        
    else
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_arrowSp:setRotation(0)
        self.ui.m_titleNode:setPositionY(0)
        self.ui.m_rewardNode:setPositionY(0)        
    end
end

function CiviMiracleDefenceRewardCell:createRewardNode(reward)
    -- dump(reward,"hxq reward is ")
    local node = cc.Node:create()
    node:setAnchorPoint(ccp(0,0))
    node:setContentSize(cc.size(640,CellRewardHeight - 4))

    local bg = CCLoadSprite:call("createScale9Sprite","BG_danse10.png")
    bg:setContentSize(cc.size(640,70))
    bg:setAnchorPoint(ccp(0.5,0))
    bg:setPosition(ccp(320,0))
    bg:setOpacity(200)
    node:addChild(bg)
    local lineSpr =  CCLoadSprite:call("createScale9Sprite","DEC_fengexian02.png")
    lineSpr:setContentSize(cc.size(640,4))
    lineSpr:setPosition(ccp(320,0))
    node:addChild(lineSpr)

    local picNode = cc.Node:create()
    picNode:setPosition(ccp(50,35))    
    node:addChild(picNode)
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(reward.value.id), picNode, CCSizeMake(56, 56))    

    local nameTxt = CCLabelIF:call("create","")
    nameTxt:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
    nameTxt:call("setString",getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",reward.value.id, "name")))
    nameTxt:call("setFontSize",18)
    nameTxt:call("setColor",cc.c3b(236,220,170))
    nameTxt:setAnchorPoint(ccp(0,0.5))
    nameTxt:setPosition(ccp(100,35))
    node:addChild(nameTxt)

    local numTxt = CCLabelIF:call("create","")
    numTxt:call("setString",reward.value.num)
    numTxt:call("setFontSize",18)
    numTxt:call("setColor",cc.c3b(236,220,170))
    numTxt:setAnchorPoint(ccp(0.5,0.5))
    numTxt:setPosition(ccp(560,35))
    node:addChild(numTxt)

    return node
end

function CiviMiracleDefenceRewardCell:onClickOpen()
	self.parent:setCellOpenState(self.index, not self.info.isOpen)
end

return CiviMiracleDefenceRewardCell