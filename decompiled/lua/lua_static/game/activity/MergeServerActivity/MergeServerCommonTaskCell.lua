local MergeServerCommonTaskCell = class("MergeServerCommonTaskCell",function (  )
    return CCTableViewCell:new()
end)

function MergeServerCommonTaskCell:create()
    local cell = MergeServerCommonTaskCell.new()
    Drequire("game.activity.MergeServerActivity.MergeServerCommonTaskCell_ui"):create(cell)
    return cell
end

--[[
"hxq cell info is " = {
    "process"      = 10
    "id"              = "32270106"
    "index"           = "7"
    "rewardId"        = "253519"
    "rewardNum"       = 8
    "targetNum"       = 100
    "target_num"      = "7"
    "task_dialog"     = "9700383"
    "task_dialog_num" = "7"
    "state"           = 0
    "task_go"         = "0"
    "task_go_type"    = "0"
    "themeid"         = "32270001"
    "btn_show"        = "0":没有前往功能 /"1":有前往
}
]]

function MergeServerCommonTaskCell:initSize(num)
    self.ui.m_bgPic:setScaleY(1)
    self.ui.m_iconNodeUp:removeAllChildren()
    self.ui.m_iconNodeDown:removeAllChildren()
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_btnNode:setPositionY(42)
    self.ui.m_countLabel:setPositionY(120)
    self.ui.m_titleNode:setPositionY(120)
    if num > 5 then
        self.ui.m_bgPic:setScaleY(1.8)
        self.ui.m_countLabel:setPositionY(223)
        self.ui.m_titleNode:setPositionY(223)
        self.ui.m_btnNode:setPositionY(100)
    end
end

function MergeServerCommonTaskCell:refreshCell(info,idx)    
    --dump(info,"hxq cell info is ")
    local rewardNum = info.rewardNum
    self:initSize(rewardNum)
    local taskTime = tonumber(info.task_time) or 1
    local name = info.task_dialog
    local param = math.floor(tonumber(info.task_dialog_num) / taskTime)
    local txt = getLang(name,param)
    txt = "<s18>"..txt
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(300,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,0.5))
    contentLabel:setPosition(ccp(-10,0))
    self.ui.m_titleNode:addChild(contentLabel)
    self.rewardId = info.rewardId
    self:setRewardIcon()
    self.getRewardFunc = info.getRewardFunc
    
 
    self.taskId = info.id
    self.jump_type = tonumber(info.task_go_type)
    self.jumpTarget = tonumber(info.task_go)
    local process = math.floor(tonumber(info.process) / taskTime)
    local targetNum = math.floor(tonumber(info.targetNum) / taskTime)
    self.ui.m_countLabel:setString(getLang("176035",tostring(process),tostring(targetNum)))
    self.state = tonumber(info.state)
    self.btn_show = info.btn_show or "1" --默认配置了跳转
    self.ui.m_getButton:setEnabled(true)
    if self.state == 0 then        
       self.ui.m_btnLabel:setString(getLang("176037"))  --176037=前往       
    elseif (self.state == 1) then
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038")) --176038=已领取
    elseif(self.state == 2) then
        self.ui.m_btnLabel:setString(getLang("176036")) --176036=领取奖励
    end
end

function MergeServerCommonTaskCell:setRewardIcon()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    
    local function createGoodsIcon(itemId,num,type)        
        local node = cc.Node:create()
        local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
        node:addChild(spr_bg)
        local goodsNode = cc.Node:create()
        node:addChild(goodsNode)
        local itemData = {}
        if tonumber(type) == RewardTypeConfig.R_EQUIP then
            itemData.type = 1 --装备
        elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
            itemData.type = 2 --龙技能
        else
            itemData.type = 0 --道具
        end
		itemData.itemId = itemId
		itemData.desScale = 1
		itemData.num = num
        LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
            
        local label_spr = CCLoadSprite:createSprite("frame_03.png")
        label_spr:setFlipX(true)   
        label_spr:setAnchorPoint(ccp(1,0))
        label_spr:setPosition(ccp(45,-45))
        CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
        node:addChild(label_spr)

        local label1 = CCLabelIF:call("create","")
        label1:call("setString",tostring(num))
        label1:call("setFontSize",20)
        label1:setAnchorPoint(ccp(1,0))
        label1:setPosition(ccp(43,-45))
        node:addChild(label1)
        return node
    end

    -- dump(rwdData,"hxq rwdData is ")
    local dis_x = 0
    local dis_y = 0
    local total = #rwdData
    for k,v in pairs(rwdData or {}) do
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        if total > 5 then --两行处理
            if k <= 5 then
                self.ui.m_iconNodeUp:addChild(node)
                node:setPositionX(dis_x)
                dis_x = dis_x + 110
            else                
                self.ui.m_iconNodeDown:addChild(node)
                node:setPositionX(dis_y)
                dis_y = dis_y + 110
            end
        else
            self.ui.m_iconNodeDown:addChild(node)
            node:setPositionX(dis_x)
            dis_x = dis_x + 110
        end        
    end
end

--点击按钮
function MergeServerCommonTaskCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    if self.state == 2 then
        if self.getRewardFunc then
            self.getRewardFunc()
        end
    else
        PopupViewController:call("removeLastPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.jump_type, self.jumpTarget)
    end
end

return MergeServerCommonTaskCell