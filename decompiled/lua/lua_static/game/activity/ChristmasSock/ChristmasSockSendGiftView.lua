
local ChristmasSockRewardCell = Drequire("game.activity.ChristmasSock.ChristmasSockRewardCell")
local ChristmasSockSendGiftView = class("ChristmasSockSendGiftView",
    function()
        return PopupBaseView:create()
    end
)
ChristmasSockSendGiftView.__index = ChristmasSockSendGiftView

function ChristmasSockSendGiftView:create(param)
    local view = ChristmasSockSendGiftView.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockSendGiftView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function ChristmasSockSendGiftView:initView(param)
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("52665518"))
    self.ui.m_greetingLabel:setString(getLang("52665513"))
    self.ui.m_greeting1:setString(getLang("52665515"))
    self.ui.m_greeting2:setString(getLang("52665516"))
    self.ui.m_greeting3:setString(getLang("52665517"))
    self.ui.m_giftLabel:setString(getLang("52665514"))
    self.ui.m_buttonLabel:setString(getLang("52665518"))
    self.ui.m_greetingLabel:setColor(cc.c3b(89,34,0))
    self.ui.m_greeting1:setColor(cc.c3b(89,34,0))
    self.ui.m_greeting2:setColor(cc.c3b(89,34,0))
    self.ui.m_greeting3:setColor(cc.c3b(89,34,0))
    self.ui.m_giftLabel:setColor(cc.c3b(89,34,0))
    self.m_selectRwd = {}
    self.CellTbl = {}
    self:registerTouchFuncs()
    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.ui.m_listNode:addChild(self.m_tableView)
    
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_christmasSockItemId))
    if toolInfo then
         local count = toolInfo:call("getCNT")
         self.ui.m_numLabel:setString("X1")
         self.ui.m_toolSp:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
         CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_itemIconSp, 50, true)
    end
    self.m_blessDialogId = 1
    -- 默认选中的祝福语、奖励
    self:initParticle()
    -- for key, v in pairs(self.ctrl.m_reward) do
    --      if key < 4 then
    --         local reward = string.split(v,";")
    --         table.insert(self.m_selectRwd,reward[1])          
    --      end
    -- end
    self.m_tableView:reloadData()
    return true
end

function ChristmasSockSendGiftView:selectCallBack(pObj)
    if pObj then
        local ccStr = tolua.cast(pObj, "CCString")
        if ccStr then
            local itemId = ccStr:getCString()  
            local isHave = false         
            for i = 1, #self.m_selectRwd, 1 do
                if self.m_selectRwd[i] == itemId then
                    table.remove(self.m_selectRwd,i)
                    isHave = true
                end
            end
            if not isHave then
                if #self.m_selectRwd == 3 then
                    -- 提示已经选够三个了
                    return
                end
                table.insert(self.m_selectRwd,itemId)
            end
        end
    end
    for i = 1, #self.CellTbl do  
        local selectState = 0
        local reward = string.split(self.ctrl.m_reward[i],";")
        local itemId = reward[1]
        for index = 1, #self.m_selectRwd do
            if self.m_selectRwd[index] == itemId then
                selectState = 1
                break;
            end
        end
        local cell = self.CellTbl[i]
        if cell then
            cell:setSelect(selectState)
        end
    end
end

function ChristmasSockSendGiftView:tableCellAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.m_reward then return end
    local  cell = ChristmasSockRewardCell:create()
    if cell then
        cell:refreshCell(self.ctrl.m_reward[luaIdx])
        if luaIdx <= #self.m_selectRwd then
            cell:setSelect(1)
        end
        self.CellTbl[luaIdx] = cell
    end
	return cell
end

function ChristmasSockSendGiftView:cellSizeForTable(tabView, idx)
	return 70, 65
end

function ChristmasSockSendGiftView:numberOfCellsInTableView(tabView)
	return #self.ctrl.m_reward
end

function ChristmasSockSendGiftView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
    registerScriptObserver(self, self.selectCallBack, "SELECT_CALLBACK")
end

function ChristmasSockSendGiftView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    unregisterScriptObserver(self, "SELECT_CALLBACK")
end

function ChristmasSockSendGiftView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_greetingSp1, x, y) 
    or isTouchInside(self.ui.m_greetingSp2, x, y) 
    or isTouchInside(self.ui.m_greetingSp3, x, y) then
        return true
    elseif not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ChristmasSockSendGiftView:onTouchMoved(x, y)
end

function ChristmasSockSendGiftView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_greetingSp1, x, y) then
        self.m_blessDialogId = 1
        self:initParticle()
    elseif isTouchInside(self.ui.m_greetingSp2, x, y) then
        self.m_blessDialogId = 2
        self:initParticle()
    elseif isTouchInside(self.ui.m_greetingSp3, x, y) then
        self.m_blessDialogId = 3 
        self:initParticle()
    elseif not isTouchInside(self.ui.m_touchNode, x, y) then
        self:onCloseButtonClick()
    end
end

function ChristmasSockSendGiftView:onClickSure()
    -- 选择三个礼物
    if #self.m_selectRwd < 3 then
        LuaController:flyHint("", "", getLang("52665520"))
        return 
    end
    -- 选择一条祝福语
    if self.m_blessDialogId == 0 then
        LuaController:flyHint("", "", getLang("52665519"))
        return
    end
    if self.ctrl.m_sendGiftCount >= self.ctrl.m_maxDailyGift then
        LuaController:flyHint("", "", getLang("52665536"))
        return
    end
    -- 道具数量
    local count = 0
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.m_christmasSockItemId))
    if toolInfo then
        count = toolInfo:call("getCNT")
    end
    if count <= 0 then
        LuaController:flyHint("", "", getLang("9711429"))
        return
    end
    local itemId = ""
    for i = 1, #self.m_selectRwd, 1 do
        itemId = itemId..self.m_selectRwd[i]
        if i < #self.m_selectRwd then
            itemId = itemId..","
        end
    end
    self.ctrl:reqSendGift(itemId,self.m_blessDialogId-1)
    self:onCloseButtonClick()
end

function ChristmasSockSendGiftView:onCloseButtonClick()
   -- CCSafeNotificationCenter:postNotification("SEND_SOCK_SUCCESS")
    PopupViewController:call("removePopupView", self)
end

function ChristmasSockSendGiftView:setRateBtnStatus(isVisible)
    self.ui.m_infoBtn:setVisible(isVisible)
end

-- 初始化例子特效
function ChristmasSockSendGiftView:initParticle(index)
    local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .."christmasSockSelect.json"
    local atlas = dpath .. "sk_christmasSockSelect.atlas" 
    if self.animationObj then
        self.animationObj:removeFromParent()
    end
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)   
        self.ui["m_greetingSp"..self.m_blessDialogId]:addChild(self.animationObj,65535)
        self.animationObj:setAnimation(0, "animation", true)
        local size = self.ui["m_greetingSp"..self.m_blessDialogId]:getContentSize()
        self.animationObj:setPosition(cc.p(size.width/2,size.height/2))
    end
    -- local index = self.m_blessDialogId
    -- self.ui.m_particleNode:removeAllChildren()
    -- local pos = cc.p(self.ui["m_particleNode_"..index.."_1"]:getPositionX(),self.ui["m_particleNode_"..index.."_1"]:getPositionY())
    -- local movePos1 = cc.p(self.ui["m_particleNode_"..index.."_2"]:getPositionX(),self.ui["m_particleNode_"..index.."_2"]:getPositionY())
    -- local movePos2 = cc.p(self.ui["m_particleNode_"..index.."_3"]:getPositionX(),self.ui["m_particleNode_"..index.."_3"]:getPositionY())
    -- self:createParticle(pos,movePos1,movePos2)
    -- pos = cc.p(self.ui["m_particleNode_"..index.."_3"]:getPositionX(),self.ui["m_particleNode_"..index.."_3"]:getPositionY())
    -- movePos1 = cc.p(self.ui["m_particleNode_"..index.."_4"]:getPositionX(),self.ui["m_particleNode_"..index.."_3"]:getPositionY())
    -- movePos2 = cc.p(self.ui["m_particleNode_"..index.."_1"]:getPositionX(),self.ui["m_particleNode_"..index.."_1"]:getPositionY())
    -- self:createParticle(pos,movePos1,movePos2,index)
end
-- 创建例子特效
function ChristmasSockSendGiftView:createParticle(pos,movePos1,movePos2,index)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."WZKuangLIzi.plist")
    if particle then 
        particle:setScale(1)
        particle:setPosition(pos)
        self.ui.m_particleNode:addChild(particle, -1)
        local moveto1 = cc.MoveTo:create(1, movePos1)
        local moveto2 = cc.MoveTo:create(0.2, movePos2)
        local callFunc = cc.CallFunc:create(function ( ... )
            self:initParticle()
        end)
        local sequence = cc.Sequence:create(moveto1,moveto2,callFunc)
        particle:runAction(sequence)
    end
end
return ChristmasSockSendGiftView



