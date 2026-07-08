--pve探索出怪
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVEMonsterView = class("PVEMonsterView",
    function ( )
        return PopupBaseView:create()
    end)

PVEMonsterView.__index = PVEMonsterView


function PVEMonsterView:create(data)
    local view = PVEMonsterView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEMonsterView.ccbi",0,nil,true,{"onClickBtnAttack","onClickBtnGiveUp"})
    if view:initView(data) then
        return view
    end
end

function PVEMonsterView:initView(data)
    registerTouchHandler(self)
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    self.ctrl = require("game.PVE2023.PVEExplore.PVEExploreCtl")
    self.PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
    self.PVEConfig = self.PVEMapCtl:getPVEConfig()
    self.monsterId = data.configId

    local eventConfig = self.ctrl:getEventConfig(data.eventId)
    self.ui.m_lb1:setString(getLang(eventConfig.result_dialog))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("52630570"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("132200"))
    self.ui.m_lb2:setString(getLang("164838"))
    
    self.ui.m_lbHP:setString("HP")
    --坐标
    local instance =  PVEMapController:call("getInstance")
	local pt = instance:call("getTilePtByIndex",  tonumber(data.pointId))
    local ptStr = table.concat({"X:",pt.x,",","Y:",pt.y})
    self.ui.m_lbPt:setString(ptStr)
    --消耗的体力
    self.ui.m_lbTili:setString("x0")

    self:setMonsterUI()
 
   
    return true
end
function PVEMonsterView:setMonsterUI()
    local monsterConfig = self.PVEConfig:getMonsterConfig(self.monsterId)
    local baseMonsterIds= string.split(monsterConfig.monster_team,";")
    local  monsterBaseConfig = self.PVEConfig:getBaseMonsterConfig(baseMonsterIds[1])
    --怪物图片
    local pngName = monsterConfig.pic or monsterBaseConfig.pic or ""
    local pic = CCLoadSprite:createSprite(pngName..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 400, true)
    self.ui.m_nodeMonster:removeAllChildren()
    self.ui.m_nodeMonster:addChild( pic)
    
    --怪物血条
    local maxBlood = tonumber(monsterConfig.soldier_number or monsterBaseConfig.soldier_number or 0)--最大血量
    local curBlood = maxBlood--当前血量
    local greenPro = curBlood/maxBlood
    local rectGreen =  self.ui.m_clipGreen:getClippingRegion()
    rectGreen.width = 270 * greenPro
    self.ui.m_clipGreen:setClippingRegion(rectGreen)
    self.ui.m_lbBlood:setString(curBlood.."/"..maxBlood)

    --怪物描述
    local lv = monsterConfig.level_show or monsterBaseConfig.level_show or ""
    local nameStr = monsterConfig.name or monsterBaseConfig.name
    self.ui.m_lbTitle:setString(getLang(nameStr) .. " Lv." .. lv)
    local desc = getLang(monsterConfig.desc or monsterBaseConfig.desc)
    self.ui.m_lbZhanli:setString(CC_CMDITOA(monsterConfig.power))
    self.ui.m_lbExp:setString(CC_CMDITOA(monsterConfig.victory_experience))
    self.ui.m_lbDesc:setString(desc)
    self.suggestPower = atoi(monsterConfig.power)
   
    --可能获得的奖励
    self.rewardId = monsterConfig.reward
    -- TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
    --兵种标记
    if monsterConfig.tag_show then
        local tagIds = string.split(monsterConfig.tag_show,";")
        self.PVEMapCtl:setFlagIcon(self.ui.m_nodeflag, tagIds, self.PVEConfig)
        self.ui.m_lbLv:setString(getLang("52631474", #tagIds))
    end
    self.monsterConfig = monsterConfig
    self:getRewardBack()
end
function PVEMonsterView:getRewardBack()
	if not self.rewardId  or   self.rewardId  == "" then return end
    local rwdData = GlobalData:call("getCachedRewardData",  self.rewardId )
    rwdData = arrayToLuaTable(rwdData)  
    if  table.isNilOrEmpty(rwdData) and  not self.isReqReward then
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
        self.isReqReward = true
        return
    end
    local monsterConfig =  self.monsterConfig
    if not string.isNilOrEmpty(monsterConfig.victory_experience) then
        table.insert(rwdData, 1, {
            type = tostring(RewardTypeConfig.R_GOODS),
            value = {
                id = '36012557',
                num = tonumber(monsterConfig.victory_experience),
            }
        })
    end 
    local finalRw = self:mergeReward(rwdData)
    PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem, finalRw, 0)
    -- TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", finalRw)
end

function PVEMonsterView:mergeReward(rwdData)
    local mapRw = {}
    for k, v in ipairs(rwdData) do
        mapRw[tostring(v.value.id)] = v
    end

    local finalRw = {}
    for k, v in pairs(mapRw) do
        v.value.num = -1
        v.itemId = v.value.id
        v.num = v.value.num
        v.type = v.type == "7" and 0 or 5
        table.insert(finalRw, v)
    end

    table.sort(finalRw, function(a, b)
        return atoi(a.value.id) > atoi(b.value.id)
    end)

    return finalRw
end

--放弃
function PVEMonsterView:onClickBtnGiveUp( )
    --二次确认
    --52630375=放弃后你将会随机移动到周围可用地格上，且再次攻击此怪物时会消耗额外体力，确认放弃？
    local text = getLang("52630375")
    local function confirmFunc()
        self.ctrl:reqExploreFinish(0)
        PopupViewController:call("removePopupView", self)
    end
    local saveTime = cc.UserDefault:getInstance():getStringForKey("PVEMonsterViewGiveUp", "")
    if saveTime ~= "" then
        saveTime = tonumber(saveTime)
        local curTime = getTimeStamp()
        if curTime < saveTime then
            confirmFunc()
            return
        end
    end
    local params = {strTip = text, 
                    strCheckIsNotShowToday = "PVEMonsterViewGiveUp",
                    onOkChkCallback = confirmFunc}
    local view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureConfirm"):create(params)
    view:setNormalView()
    PopupViewController:addPopupView(view)
   
end
--攻击
function PVEMonsterView:onClickBtnAttack()
    local confirm = function() 
        self.ctrl:reqExploreFinish(1)
        PopupViewController:call("removePopupView", self)
    end
    
    if self.suggestPower > PVEDataCtl:getPower() then
        local warningTips = getLang('52630026')
        YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
    else
        confirm()
    end
end
function PVEMonsterView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)  
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
end
function PVEMonsterView:onExit( ... )
	-- body
	CCCommonUtilsForLua:call("setHardExitEnabled", true) 
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
function PVEMonsterView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function PVEMonsterView:onTouchMoved(x, y)

end

function PVEMonsterView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        -- self:call("closeSelf")
    end
end


return PVEMonsterView