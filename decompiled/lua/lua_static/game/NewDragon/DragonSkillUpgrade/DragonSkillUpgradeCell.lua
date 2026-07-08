-- @Author:fenghaibin 
-- @Date: 2022-08-11
-- @Description: 龙技能升级&强化 主页面cell

local DragonSkillUpgradeCell = class("DragonSkillUpgradeCell", cc.TableViewCell)
local specialSKillIds = {
    ["4910252"] = 1
    ,["4910253"] = 1
    ,["4910254"] = 1
    ,["4910255"] = 1
    ,["4910256"] = 1
    ,["4910257"] = 1
}
function DragonSkillUpgradeCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillUpgradeCell.ccbi",0,nil,true,
    {'onSelect','onClickLock'})
    self.ui.m_btnSelect:setSwallowsTouches(false)
end

function DragonSkillUpgradeCell:refreshCell( info, idx )
    self.idx = idx
    self.data = info
    self.uuid = info.uuid
    self.dragonUuid = info.dragonUuid
    self.rootView = info.rootView
    self.count = info.count
    self.itemId = info.itemId
    self.level = info.level
    self.isLock = info.lock -- 0:未锁 1:已锁    
    self.selectNum = info.selectNum
    self.exp_type = info.exp_type
    self.quality = info.quality
    self.ui.m_useTxt:setString(tostring(self.selectNum))

    self.ui.m_picNode:removeAllChildren()
    local itemData = {
        type = self.exp_type ~= 0 and 0 or 2,
        itemId = self.itemId,
    }
    local iconNode = cc.Node:create()
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 75, nil, nil, nil, true)
    if iconNode then
        self.ui.m_picNode:addChild(iconNode)
    end
    self.ui.m_toolCount:setString('x'..CC_ITOA(self.count))

    --技能描述
    if self.exp_type == 0 then
        self:setSkillLockIcon()
    end
end

--如果是技能，显示加解锁
function DragonSkillUpgradeCell:setSkillLockIcon()
    local suoPicName = "ICON_suo02.png"
    --显示技能锁
    if self.isLock == 1 then
        suoPicName = "ICON_suo01.png"
    end
    local suoSpr = CCLoadSprite:call("createSprite",suoPicName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", suoSpr, 50, true)
    self.ui.m_picNode:addChild(suoSpr)
    suoSpr:setPosition(ccp(25,25))
end

function DragonSkillUpgradeCell:checkIsSpecial(itemId)
    return specialSKillIds[itemId] or 0
end

--检查可使用最大值
function DragonSkillUpgradeCell:getMaxNumToMaxLevel(numMax)
    local new_num = self.rootView:getCanUseSkillMaxNum(self.itemId,self.level,numMax,self.exp_type, self.idx + 1)
    return new_num
end

function DragonSkillUpgradeCell:getNumMax( )
    return self.count
end

function DragonSkillUpgradeCell:onSelect()
    if self.rootView.editLock and not self.rootView.m_showWillHave  then
        return
    end
    if self.isLock == 1 then
        LuaController:flyHint("", "", getLang("52512333"))
        return 
    end
    local function callback(num) 
        self.data.selectNum = num
        self.rootView:refreshSelectSkillTools(self.itemId,self.level,num,self.exp_type)
    end

    local numMax = self:getNumMax()
    local num = math.max(0, numMax)
    num = math.min(num, self:getMaxNumToMaxLevel(num))
    num = math.min(self.selectNum + num, numMax)

    local params = {
        maxNum = num,
        call_func = callback,
        curNum = self.selectNum, 
        numCount = numMax,
        itemId = self.itemId,
        exp_type = self.exp_type,
        quality = self.quality,
        level = self.level
    }

	local view = Drequire("game.NewDragon.DragonSkillUpgrade.DragonSkillUpgradeSelect"):create(params)
	PopupViewController:addPopupView(view)
end

--解锁/加锁
function DragonSkillUpgradeCell:onClickLock()
    if self.exp_type == 1 then
        return
    end
    local lock = 0 --0:加锁；1:解锁
    if self.isLock == 1 then
        lock = 1 
    end
    local skillUuids = {}
    local key = tostring(self.itemId)..";"..tostring(self.level)
    local uuids = self.rootView.lockArrTbl[key] or ""
    skillUuids = string.split(uuids,";")
    if #skillUuids > 0 then
        local cmd = NewDragonSkillLockCmd.create(lock, skillUuids)
        cmd:send()
    end
end

return DragonSkillUpgradeCell