--@author: mm
--@date: 2017-01-17

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local math = math
local string = string
local cc = cc
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local CCLoadSprite = CCLoadSprite
local isTouchInside = isTouchInside
local isTouchTriggered = isTouchTriggered
local CCCommonUtils = CCCommonUtilsForLua
local CC_ITOA = CC_ITOA
local CC_SECTOA = CC_SECTOA
local CC_CMDITOAL = CC_CMDITOAL
local RewardType = RewardTypeConfig
local ToolController = ToolController

local WORLD_MINE_GET_REWARD = "neutral.score.reward.receive"
local NOTICE_WORLD_MINE_GET_REWARD = "NOTICE_WORLD_MINE_GET_REWARD"
--const
local WORLD_MINE_REWARD_SWITCH = "world.mine.reward.switch"

--class
local WorldMineRewardCell = class("WorldMineRewardCell",
    function()
        -- return cc.LayerColor:create(cc.c4b(255,0, 0, 255))
        return cc.LayerColor:create()
    end
)

--fields
WorldMineRewardCell.m_startPoint = cc.p(0, 0)
WorldMineRewardCell.m_titleIndex = -1 --代表的标题索引，如果<0，则不是标题，不进行动作。

--functions
function WorldMineRewardCell:create() -- WorldMineRewardCell|void
    local view = WorldMineRewardCell.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function WorldMineRewardCell:initView() -- bool|void
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/WorldMineRewardCell_Lua.ccbi"
    -- local ccbiURL = "ccbi/WorldMineScoreCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("WorldMineRewardCell loadccb error")
        return false
    else
        Dprint("WorldMineRewardCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())
    Dprint("WorldMineRewardCell:initView", self:getContentSize().width, self:getContentSize().height)

    -- if (self.m_type==7) then
    --     local icon = CCLoadSprite:call("createSprite", "flower_iconNew.png")
    --     self.m_Starsprite:getParent():addChild(icon)
    --     local px, py = self.m_Starsprite:getPosition()
    --     icon:setPosition(px - 50, py)
    -- end
    
    -- self.m_headImgNode = HFHeadImgNode:call("create")

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function WorldMineRewardCell:onEnter()
    -- CCNode:onEnter()
    self:setTouchEnabled(true)
    -- registerScriptObserver(self, self.refreshGetScoreRank , NOTICE_WORLD_MINE_GET_REWARD)

end

function WorldMineRewardCell:onExit()
    self:setTouchEnabled(false)
    -- unregisterScriptObserver(self, NOTICE_WORLD_MINE_GET_REWARD)

    -- CCNode:onExit()
end

function WorldMineRewardCell:onTouchBegan(x, y)
    if (self.m_mainNode:isVisible() and isTouchInside(self.m_myTouchNode, x, y)) then
        self.m_startPoint = cc.p(x, y)
        return true
    end
    return false
end

function WorldMineRewardCell:onTouchEnded(x, y)
    if isTouchTriggered(x, y, self.m_startPoint) then
        if (self.m_titleIndex > 0) then --只对标题生效。
            CCSafeNotificationCenter:postNotification(WORLD_MINE_REWARD_SWITCH, CCInteger:create(self.m_titleIndex))
        end
    end
end

function WorldMineRewardCell:onClickOpen(rat) --void
--//    if (CCCommonUtils:isFlip()) {
--//        rat = rat*-1
--//    }
    local rotateto = cc.RotateTo:create(0.2, rat)
    self.m_jiantouSpr:runAction(rotateto)
end

function WorldMineRewardCell:setTitleData(title, type, tindex) --void|string,int,int
    Dprint("WorldMineRewardCell:setTitleData type/tindex", type, tindex)
    self.m_titleIndex = tindex
    self.m_titleLabel:setString(_lang_1("165224", title)) --0-50000积分
    self.m_itemNode:setVisible(false)
    self.m_itemNodeNew:setVisible(false)
    self.node_button:setVisible(false)
    self.m_subTitleNode:setVisible(false)
    self.m_mainNode:setVisible(true)
    if (type == true) then
        self:onClickOpen(90)
    else
        self:onClickOpen(0)
    end
end

function WorldMineRewardCell:setSubTitleData(title , dialogId) --void|string
    Dprint("WorldMineRewardCell:setSubTitleData")
    self.m_titleIndex = -1
    self.m_subTitleLabel:setString(_lang_1(dialogId, title)) --第20-100名
    self.m_itemNode:setVisible(false)
    self.m_itemNodeNew:setVisible(false)
    self.node_button:setVisible(false)
    self.m_mainNode:setVisible(false)
    self.m_subTitleNode:setVisible(true)
end

function WorldMineRewardCell:setItemData(itemId,nameStr,countStr,itemType) --void|int,string,int,int
    Dprint("WorldMineRewardCell:setItemData")
    self.m_titleIndex = -1
    self.m_iconNode:removeAllChildren()
    self.m_nameLabel:setString(nameStr)
    local str = " X" .. CC_CMDITOA(countStr)
    self.m_numLabel:setString(str)
    if (itemType==RewardType.R_GOODS) then
        Dprint("WorldMineRewardCell:setItemData goods! 1")
        local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua",itemId)
        local pic = CCLoadSprite:createSprite(CCCommonUtils:call("getIcon", CC_ITOA(info:getProperty("itemId"))), CCLoadSpriteType.CCLoadSpriteType_GOODS)
        if pic ~= nil then
            local iconBg = CCLoadSprite:createSprite(CCCommonUtils:call("getToolBgByColor", info:getProperty("color")))
            CCCommonUtils:call("setSpriteMaxSize", iconBg, 50, true)
            self.m_iconNode:addChild(iconBg)
            CCCommonUtils:call("setSpriteMaxSize", pic, 50, true)
            self.m_iconNode:addChild(pic)
        end
        Dprint("WorldMineRewardCell:setItemData goods! 2")
    elseif (itemType==RewardType.R_EQUIP) then
        Dprint("WorldMineRewardCell:setItemData equip! 1")
        local picStr = CCCommonUtils:call("getPropById", CC_ITOA(itemId), "icon")
        picStr = picStr .. ".png"
        Dprint("picStr=", picStr)
        local pic = CCLoadSprite:createSprite(picStr,CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if pic ~= nil then
            local colorStr = CCCommonUtils:call("getPropById", CC_ITOA(itemId), "color")
            local iconBg = CCLoadSprite:createSprite(CCCommonUtils:call("getToolBgByColor", atoi(colorStr)))
            CCCommonUtils:call("setSpriteMaxSize", iconBg, 50, true)
            self.m_iconNode:addChild(iconBg)
            CCCommonUtils:call("setSpriteMaxSize", pic, 50, true)
            self.m_iconNode:addChild(pic)
        end
        local name=CCCommonUtils:call("getPropById", CC_ITOA(itemId), "name")
        self.m_nameLabel:setString(_lang(name))
        Dprint("WorldMineRewardCell:setItemData equip! 2")
    else
        Dprint("WorldMineRewardCell:setItemData other! 1")
        local pic = CCLoadSprite:createSprite(CCCommonUtils:call("getResourceIconByType", itemType),CCLoadSpriteType.CCLoadSpriteType_DEFAULT)
        if pic ~= nil then
            CCCommonUtils:call("setSpriteMaxSize",pic, 50, true)
            self.m_iconNode:addChild(pic)
        end
        Dprint("WorldMineRewardCell:setItemData other! 2")
    end
    
    self.m_itemNode:setVisible(true)
    self.m_itemNodeNew:setVisible(false)
    self.node_button:setVisible(false)
    self.m_subTitleNode:setVisible(false)
    self.m_mainNode:setVisible(false)
end

function WorldMineRewardCell:setItemDataNew(info) --void|int,string,int,int
    Dprint("WorldMineRewardCell:setItemDataNew")
    self.m_titleIndex = -1

    for k=1,5 do 
        local node = self["m_node"..k]
		local picNode = self["m_pic"..k]
		local numLabel = self["m_labelPoint"..k]
		local spBg = self["m_spBg"..k]
        if info[k] and node and picNode and numLabel and spBg then
            node:setVisible(true)
			picNode:removeAllChildren() 
			picNode:setVisible(true) 
			local itemType = 0
			if info[k].type == "37" then -- 龙技能
				itemType = 2
			end
			local itemData = { type = itemType, itemId = info[k].value.id, num=tonumber(info[k].value.num) }
			LibaoCommonFunc.createItemInfoShow(itemData, picNode, 65, nil, numLabel, nil, true)
        else
            if node then
                node:setVisible(false)
            end
    		if picNode then 
    			picNode:setVisible(false)
    		end
    	end
    end
    
    self.m_itemNodeNew:setVisible(true)
    self.m_itemNode:setVisible(false)
    self.node_button:setVisible(false)
    self.m_subTitleNode:setVisible(false)
    self.m_mainNode:setVisible(false)
end

function WorldMineRewardCell:setButtonCell( rewardId , isGet , isEnough) -- 1,2,3
    self.m_rewardId = rewardId
    Dprint("WorldMineRewardCell:setSubTitleData")
    self.m_titleIndex = -1
    self.m_itemNode:setVisible(false)
    self.m_itemNodeNew:setVisible(false)
    self.m_mainNode:setVisible(false)
    self.m_subTitleNode:setVisible(false)
    self.node_button:setVisible(true)
    CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("105036"))
    if isGet == "1" then
        self.m_buyBtn:setEnabled(false)
    elseif not isEnough then
        self.m_buyBtn:setEnabled(false)
    else
        self.m_buyBtn:setEnabled(true)
    end
end

function WorldMineRewardCell:onBuyBtnClick(  )
    self:getRewardRankCommand()
end

function WorldMineRewardCell:getRewardRankCommand()
    local getRewardRankCommand = Drequire("game.command.WorldMineGetRewardCommand")
    local cmd = getRewardRankCommand:create(WORLD_MINE_GET_REWARD, NOTICE_WORLD_MINE_GET_REWARD , tonumber(self.m_rewardId))
    cmd:send()
end

function WorldMineRewardCell:refreshGetScoreRank( dict )
    local dictT = dictToLuaTable(dict)
    dump(dictT , "cjy dictT WorldMineRewardCell")
    if tonumber(dictT.index) == self.m_rewardId then
        self.m_buyBtn:setEnabled(false)
    end
end
return WorldMineRewardCell


