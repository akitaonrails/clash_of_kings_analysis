
local HeroSkillBaseCell = class("HeroSkillBaseCell", function (  )
    return cc.Layer:create()
end)

function HeroSkillBaseCell:ctor( skillInfo )
    -- body
    self.skillInfo = skillInfo

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CreatorHeroSkillLayerCell.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    self:addChild(node)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self:setData(self.skillInfo)
end


function HeroSkillBaseCell:setData( skillInfo )


--  标记说明:
--  <c FFFFFFFF>颜色-从当前定义开始生效，直到遇到下个颜色标记 RGBA次序 16进制颜色格式,支持半透明
--  <s 字体大小数字>字体大小-从当前定义开始生效一直到遇到下个定义服
--  <h 超链接文本@自定义超链接参数数据>
--  <n>代码中的硬回车换行符,如果在文本文件中编辑不需要，直接回车换行就可以
--  <$ id>参数替代字符 需与程序约定id的意义 比如name代表玩家真实名称等。。。
--  <p 图片名称>
 
--  颜色默认白色
--  字体大小默认12号
 
--  样本:
-- 这是一个12号字,<s 13>欢迎<c 00ff00ff><$ name><c ffffffff>来到游戏。<c ff000088>颜<c ffff0088>色<c ff00ff88>透明<p icon29x29.png>COKICON<c 0000ffff><h 超链接@stringParamTest><c ffffffff>恢复颜色,强制换行<n><s 25>25号字大不大?大不大<s 14>不大真不大
--  */


-- /**
--  map<string , string > escMap;
--  escMap["name"]="张三哥";
--  IFHyperlinkText* pUI= IFHyperlinkText::create("<s 12>这是一个普通文本,欢迎<c 00ff00ff><$ name><c ffffffff>来到游戏。<c ff000088>红颜色半透明来了<c 0000ffff><h 超链接@stringParamTest><c ffffffff>恢复颜色<n>强制换个行<s 25>25号字<p icon29x29.png>大不大?大不大<s 14>不大真不大", Size(300,200),escMap);
    -- body
    self.m_nextDesLabel:setString("")
    self.m_nextNumLabel:setString("")
    self.m_unlockLabel:setString("")
    self.m_btnLabel:setString("")
    self.m_upNode:setVisible(false)
    self.m_btnUpLevel:setVisible(false)
    self.m_btnUpStar:setVisible(false)
    self.m_btnUpLevel:setEnabled(true)
    self.m_btnUpStar:setEnabled(true)
    self.m_nowNode:removeAllChildren()
    self.m_nextNode:removeAllChildren()
    -- 169836    升级
    self.m_upTxt:setString(getLang("169836"))
    self.skillInfo = skillInfo
    local heroInfo = skillInfo:getHeroInfo()
    -- dump(heroInfo, "hero skill cell info+++")
    if nil == heroInfo then
        return
    end

    self.m_picNode:removeAllChildren()
    local picstr = skillInfo:getIconStr()
    MyPrint("skillInfo .id ", skillInfo.id)
    MyPrint("picstr .... ", picstr)
    local spr = CCLoadSprite:call("createSprite", picstr)
    self.m_picNode:addChild(spr)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
    -- 105455=当前等级
    
    self.m_nowDesLabel:setString(getLang("105455") .. " " .. skillInfo:getPreDescription())

    if skillInfo:isObtain() == false then
        -- CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        local star = skillInfo:getObtainStarOfHero()
        -- 169844    {0}星解锁
        self.m_unlockLabel:setString(getLang("169844", tostring(star)))
        self.m_nowNumLabel:setString(skillInfo:getAddDescriptionByLevel(1))
        self.m_lvLabel:setString("1")

        if skillInfo:getObtainStarOfHero() == heroInfo:getCurStar() + 1 then
            if skillInfo:getHeroInfo():isObtain() then
                -- 显示升星按钮
                -- self.m_btnUpStar:setVisible(true)
                -- 169833    升星
                -- self.m_btnLabel:setString(getLang("169833"))
            end
        else
            -- 什么都不显示
        end
    else
        self.m_nowNumLabel:setString(skillInfo:getAddDescriptionByLevel(skillInfo:getLevel()))
        if skillInfo:getLevel() <  skillInfo:getMaxLevel() then
            -- 105456=下一等级
            -- self.m_nextDesLabel:setString(getLang("105456") .. " " .. skillInfo:getPreDescription())
            -- self.m_nextNumLabel:setString(skillInfo:getAddDescriptionByLevel(skillInfo:getLevel() + 1))
            
            if skillInfo:getHeroInfo():isObtain() then
                -- 显示升级按钮
                -- self.m_btnUpLevel:setVisible(true)
                -- self.m_upNode:setVisible(true)
            end
        else
            -- 169843    已达最大等级
            self.m_unlockLabel:setString(getLang("169843"))
            -- 不显示按钮
        end
        self.m_lvLabel:setString(tostring(skillInfo:getLevel()))
    end
    if heroInfo.obtain and heroInfo.state == HeroState.Dead or heroInfo.state == HeroState.Captured then
        -- CCCommonUtilsForLua:call("setSpriteGray", spr, true)
    end
    self.m_nowNumLabel:setPositionX(self.m_nowDesLabel:getPositionX() + self.m_nowDesLabel:getContentSize().width)
    -- self.m_nextNumLabel:setPositionX(self.m_nextDesLabel:getPositionX() + self.m_nextDesLabel:getContentSize().width)
    
    -- local width1 = self.m_nowDesLabel:getContentSize().width + self.m_nowNumLabel:getContentSize().width
    -- local lwidth1 = 0

    local nowLabel1 = self.m_nowDesLabel:getString()
    local nowLabel2 = self.m_nowNumLabel:getString()
    local curLevel = skillInfo:getValueByLevel(skillInfo:getLevel())
    if nowLabel1 ~= "" and nowLabel2 ~= "" then
        if self.m_nowDesLabel:getContentSize().width < 311 and self.m_nowDesLabel:getContentSize().width + self.m_nowNumLabel:getContentSize().width > 316 then
            nowLabel1 = nowLabel1 .. "\n"
        end

        nowLabel2 = self:processLevelLabel(curLevel, nowLabel2)
        -- +持续时间
        local ret = ''
        local lastTime = CCCommonUtilsForLua:call("getPropById", skillInfo.id, "description1_duration")
        if lastTime ~= "" then
            ret = ret .. getLang("5502544", lastTime)
        end

        -- 5502545    ,冷却时间{0}小时
        local cd_time = self:getCDTime(skillInfo.id, heroInfo)
        cd_time = cd_time / (60 * 60)
        local roundcdtime = math.floor(cd_time)
        if roundcdtime - cd_time == 0 then
            cd_time = tostring(cd_time)
        else
            cd_time = string.format("%.1f", cd_time)
        end
        if tonumber(cd_time) > 0 then
            ret = ret .. getLang("5502545", cd_time)
        end


        local str1 = nil
        local pos = string.find(nowLabel1, '{0}')
        if pos then
            -- MyPrint("str1 ~~~~~~", nowLabel1)
            str1 = "<s 15><c 939393ff>" .. string.sub(nowLabel1, 1, pos-1) .. "<c 939393ff>" .. nowLabel2 .. "<c 939393ff>"
            local length = string.len(nowLabel1)
            if pos+3 < length then
                str1 = str1 .. string.sub(nowLabel1, pos+3, length) .. ret
            else
                str1 = str1 .. ret
            end
        else
            str1 = "<s 15><c 939393ff>" .. nowLabel1 .. "<c 939393ff>" .. nowLabel2 .. "<c 939393ff>" .. ret
        end

        MyPrint("str1 ", str1)
        local label1 = IFHyperlinkText:call("create", str1, cc.size(316,0))
        label1:setAnchorPoint(cc.p(0, 0.5))
        self.m_nowNode:addChild(label1)
    end

    -- local nextLabel1 = self.m_nextDesLabel:getString() 
    -- local nextLabel2 = self.m_nextNumLabel:getString()
    -- if nextLabel1 ~= "" and nextLabel2 ~= "" then
    --     if self.m_nextDesLabel:getContentSize().width < 311 and self.m_nextDesLabel:getContentSize().width + self.m_nextNumLabel:getContentSize().width > 316 then
    --         nextLabel1 = nextLabel1 .. "\n"
    --     end
        
    --     nextLabel2 = self:processLevelLabel(curLevel, nextLabel2)
    --     local str2 = "<s 15><c 939393ff>" .. nextLabel1 .. "<c 939393ff>" .. nextLabel2
    --     MyPrint("str2 ", str2)
    --     local label2 = IFHyperlinkText:call("create", str2, cc.size(316,0))
    --     label2:setAnchorPoint(cc.p(0, 1))
    --     self.m_nextNode:addChild(label2)
    -- end

    self.m_nowDesLabel:setString("")
    self.m_nowNumLabel:setString("")
    self.m_nextDesLabel:setString("")
    self.m_nextNumLabel:setString("")

    self.m_nameLabel:setString(skillInfo:getName())
end

function HeroSkillBaseCell:processLevelLabel( levelNum, oldLevelLabelTxt )
    -- dump("HeroSkillBaseCell:processLevelLabel+++ ".. levelNum ..", "..oldLevelLabelTxt)
    local newLevelTxt = oldLevelLabelTxt
    if levelNum == 0 then --level等于0，则视为无效数据，不显示相关信息
        newLevelTxt = ""
    end
    return newLevelTxt
end

function HeroSkillBaseCell:onEnter(  )
    -- body
    local function onGetSkillUpEnd( ref )
        if ref == nil then
            return
        end
        local id = ref:getCString()
        -- if id ~= self.skillInfo.id then
        --  return
        -- end
        self:setData(self.skillInfo)
    end
    local handler1 = self:registerHandler(onGetSkillUpEnd)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "hero_info_back_upskill")

end

function HeroSkillBaseCell:onExit(  )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_upskill")
    -- body
end

function HeroSkillBaseCell:getCDTime( skillId, heroInfo  )
    local cd_time = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cd_time"))
    -- MyPrint("str1 cd_time", cd_time)
    cd_time = cd_time * 60
    -- 增加作用号的作用
    local effId = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cdtime_effect"))
    -- MyPrint("str1 effId", effId)
    if effId == 0 then
        return cd_time
    end

    if nil == heroInfo then
        return cd_time
    end

    local value = heroInfo:getStaticEffValueOnEquipAndSuit(effId)
    cd_time = cd_time * (1 - value / 100)
    cd_time = math.max(cd_time, 0)
    cd_time = math.floor(cd_time)
    -- MyPrint("str1 cd_time2 ", cd_time)
    return cd_time
end




---------------------------------------------------------------------
local integrateCreatorHeroCell = class("integrateCreatorHeroCell",
    function()
        return cc.Layer:create()
    end
)
integrateCreatorHeroCell.__index = integrateCreatorHeroCell

function integrateCreatorHeroCell:create(info,parentNode)
    local ret = integrateCreatorHeroCell.new()
    Drequire("game.WelfareIntegrate.creatorHero.integrateCreatorHeroCell_ui"):create(ret)
    ret:initView(info,parentNode)
    return ret
end

local speak_index_def1 = 1
local speak_index_def2 = 2
local speak_index_share = 3
local speak_index_got_equip = 4
local speak_index_got_heart = 5
local speak_index_heart_is_full = 6
-- 180193=今日已签到，请明天再来
-- 180194=今日已分享，请明天再来
-- 180195=需要主城15级才能解锁英雄殿堂
-- 180196=将我放入“建筑总管”官职可发挥我的全部属性效果。
-- 180197=尊敬领主你好，我是超强建筑英雄，减少建造资源消耗，缩短建造时间，轻松提高建等级。
-- 180198=旅行者装备也能减少建造资源消耗，缩短建造时间，和我搭配实在是太合适了。
-- 180199=感谢你对我的信任，明天也记得要来哦。
-- 180200=看啊！金闪闪的旅行者装备！别忘了装备它。
-- 180201=对，让盟友帮助你，可以事半功倍。
-- 180202=分享，这是个美丽的词汇。
-- 180188=签到
-- 180189=分享
-- 180190=已签到
-- 180191=已分享
-- 180192=（主城15级解锁英雄殿堂）
-- 180203=专属英雄
-- 180204=专属技能
-- 180205=满级天赋属性
-- 180206=缩短建造建筑时间1~15小时\n降低建造建筑粮食消耗1,000,000~20,000,000\n降低建造建筑木头消耗1,000,000~20,000,000
-- 180207=领主大人，我感受到了您的热情，我愿意听从您的指挥，您可以在英雄殿堂召唤我。
-- 180208=需要好感度达到{0}
-- 180209=造物者的赠礼
-- 180225=好感度已达最大值

function integrateCreatorHeroCell:initView(info,parentNode)
    -- dump(info,"integrateCreatorHeroCell:initView+++")
    self.needStay = 0
    self.info = info
    self.actCtrl = info.actCtrl
    self.ui.m_labelTianFuTitle:setString(getLang("180205"))
    self.ui.m_labelSkillTitle:setString(getLang("180204"))
    self.ui.m_labelTianFu1:setString(getLang("180206"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goBtn, getLang("106228"))    

    self.tblAllSpeak = {}
    self.tblAllSpeak[speak_index_def1] = {getLang("180197")}
    self.tblAllSpeak[speak_index_def2] = {getLang("180198")}
    self.tblAllSpeak[speak_index_share] = {getLang("180202")}
    self.tblAllSpeak[speak_index_got_equip] = {getLang("180200")}
    self.tblAllSpeak[speak_index_got_heart] = {getLang("180199")}
    self.tblAllSpeak[speak_index_heart_is_full] = {getLang("180207")}
    self.ui.m_labelSpeak1:setString(getLang("169436"))
    self.ui.m_labelSpeak3:setString(getLang("180192", tostring(ImperialSceneLuaManager.getInstance().heroSceneOpenMinLevel)))  --180192=（主城{0}级解锁英雄殿堂）
    self.ui.m_speakMainNode:setVisible(false)

    local picName = "creatorHeroBg.png"
    local spr = nil
    local icon = CCLoadSprite:call("getSF", picName)
    if icon ~= nil then 
        spr = CCLoadSprite:call("createSprite",picName)
    else
        dump(picName, "error+++:bg icon is not found")
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    end
    self.ui.m_picNode:addChild(spr)

    local sprBox = CCLoadSprite:call("createSprite","bigSell_guan.png")
    self.ui.m_nodeBox:addChild(sprBox)
    self.boxSpr = sprBox

    local sprHeart = CCLoadSprite:call("createSprite","creatorHeroHeart.png")
    self.ui.m_nodeHeart:addChild(sprHeart)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    parentNode.topHeartNode = self.ui.m_nodeHeart
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:updateHeroView( )
    if self.ui.m_btnCheck then 
        self.ui.m_btnCheck:setVisible(false)
    end
    if self.ui.m_btnDisagree then 
        self.ui.m_btnCheck:setVisible(false)
    end
end

local creator_hero_id = 53542
function integrateCreatorHeroCell:updateHeroView( )
    self.m_heroInfo = HeroManager.getHeroInfoById(creator_hero_id)
    if nil == self.m_heroInfo then
        return false
    end

    CCLoadSprite:call("loadDynamicResourceByName", "science")
    self.m_baseData = self.m_heroInfo:getAllBaseSkillInfo()
    self.ui.m_nodeSkills:removeAllChildren()
    -- dump(self.m_baseData, "self.m_baseData123+++",10)
    for k,v in pairs(self.m_baseData) do 
        cell = HeroSkillBaseCell.new(self.m_baseData[k])
        cell:setPosition(-320, -140*k)
        self.ui.m_nodeSkills:addChild(cell)
    end
end

function integrateCreatorHeroCell:updatePro()
    self.ui.m_proLabel:setString(self.actCtrl.curPoint..'/'..self.actCtrl.nextPoint)
    local scaleX = self.actCtrl.curPoint / self.actCtrl.nextPoint
    if scaleX > 1 or scaleX < 0 then 
        scaleX = 1 
    end
    self.ui.m_proSprite:setScaleX(scaleX)
end

function integrateCreatorHeroCell:startSpeak(bStart)
    local function resetSpeakTimer( bKill )
        if bKill then 
            if self.speakId then
                self:getScheduler():unscheduleScriptEntry(self.speakId)
                self.speakId = nil
            end
        else
            self.speakId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateSpeak(dt) end, self.actCtrl.speakIntevalTime, false)
        end
    end 
    if not bStart then 
        resetSpeakTimer(true)
        return
    end
    if not self.actCtrl then 
        return
    end
    if self.actCtrl.isHeartFull and tonumber(self.actCtrl.rewardNum) == 0 then 
        resetSpeakTimer(true)
        self.needStay = 0
        self:showSpeak(speak_index_heart_is_full)
    elseif self.actCtrl.isShareing then 
        resetSpeakTimer(true)
        self.actCtrl.isShareing = false
        self:showSpeak(speak_index_share)
        resetSpeakTimer(false)
    elseif self.actCtrl.gotHeart then 
        resetSpeakTimer(true)
        self.actCtrl.gotHeart = false
        self:showSpeak(speak_index_got_heart)
        resetSpeakTimer(false)
   elseif self.actCtrl.gotEquip then 
        resetSpeakTimer(true)
        self.actCtrl.gotEquip = false
        self:showSpeak(speak_index_got_equip)
        resetSpeakTimer(false)
    else 
        resetSpeakTimer(true)
        resetSpeakTimer(false)
        self:showSpeak(speak_index_def1)
    end
end

function integrateCreatorHeroCell:onTouchBegan(x, y)
    self.touchMoved = true
    if self.boxSpr and touchInside(self.boxSpr, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end
    return false
end

function integrateCreatorHeroCell:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchMoved = true
    end
end

-- 1 = {
--     "type"  = "7"
--     "value" = {
--         "id"  = "211636"
--         "num" = "200"
--     }
-- }
-- 2 = {
--     "type"  = "14"
--     "value" = {
--         "id"  = "10000404
--         "num" = "1"
--     }
-- }
function integrateCreatorHeroCell:onTouchEnded(x, y)
    if not self.touchMoved and self.boxSpr and touchInside(self.boxSpr, x, y) then
        self:showRewards()
    end
end

function integrateCreatorHeroCell:showRewards()
    -- dump(self.tblWaitReward, "integrateCreatorHeroCell:showRewards+++")
    if self.tblWaitReward and #self.tblWaitReward > 0 then 
        dump(self.tblWaitReward,"waitting reward+++")
        return
    end
    if tonumber(self.actCtrl.curLv) >= self.actCtrl.maxLv and tonumber(self.actCtrl.rewardNum) == 0 then 
        return 
    end
    local allRwd = nil
    local isCanGetRwds = false
    self.tblWaitReward = {}
    if tonumber(self.actCtrl.rewardNum) > 0 then
        allRwd = self.actCtrl:getCurReward()
        isCanGetRwds = true
        local curRewardId = allRwd.reward
        GlobalData:call("checkAndRequestRewardData", curRewardId)
        local rwd = GlobalData:call("getCachedRewardData", curRewardId)
        dump(curRewardId,"get cached reward data+++")
        if rwd then 
            local rwdData = arrayToLuaTable(rwd)
            -- dump(rwdData, "reward+++",10) 
            table.insert(rwdData, 1, {type=1000, label=getLang('180208', allRwd.sum_num)}) --180208=需要好感度达到{0}
            allRwd = rwdData
            -- dump(allRwd, "allRwd+++",10) 
        else
            self.tblWaitReward[1] = curRewardId
            dump(curRewardId,"no cached reward data+++")
            return
        end
    else
        allRwd = self.actCtrl:getAllReward()
        for k, v in pairs(allRwd) do 
            local rwd = GlobalData:call("getCachedRewardData", v.reward)
            if not rwd then 
                self.tblWaitReward[#self.tblWaitReward+1] = v.reward
                -- dump(v.reward,"no cached reward data2+++")
                GlobalData:call("checkAndRequestRewardData", v.reward)
            end
        end
        if #self.tblWaitReward > 0 then 
            return
        end

        local tblTmp = {}
        for k, v in pairs(allRwd) do 
            local rwd = GlobalData:call("getCachedRewardData", v.reward)
            local rwdData = arrayToLuaTable(rwd)
            tblTmp[#tblTmp+1] = {type=1000, label=getLang("180208", allRwd[k].sum_num)}
            for k,v in pairs(rwdData) do 
                tblTmp[#tblTmp+1] = v
            end
        end
        allRwd = tblTmp
        -- dump(allRwd, "allRwd22+++",10) 
    end
    local integrateCreatorHeroRewardView = Drequire("game.WelfareIntegrate.creatorHero.integrateCreatorHeroRewardView")
    local view = integrateCreatorHeroRewardView.create(allRwd, getLang("138108"), "", isCanGetRwds)-- 138108=奖励
    PopupViewController:call("addPopupView", view)
end

function integrateCreatorHeroCell:updateSpeak()
    if not self.curSpeakIndex then 
        self.curSpeakIndex = 0
    end
    self.curSpeakIndex = self.curSpeakIndex + 1
    if self.curSpeakIndex > 2 then 
        self.curSpeakIndex = 1
    end
    self:showSpeak(self.curSpeakIndex)
end

function integrateCreatorHeroCell:showSpeak(speakIndex)
    dump(speakIndex,"integrateCreatorHeroCell:showSpeak+++")
    if self.needStay and self.needStay > 0 then 
        if speakIndex == speak_index_def1 or speakIndex == speak_index_def2 then 
            self.needStay = self.needStay - 1
            return 
        else
            self.needStay = 0
        end
    end
    self.ui.m_goBtn:setVisible(false)
    local text = self.tblAllSpeak[speakIndex][1]
    self.ui.m_labelSpeak2:setString(text)
    local size = self.ui.m_labelSpeak2:getContentSize()
    local posy = self.ui.m_labelSpeak2:getPositionY() - size.height
    self.ui.m_labelSpeak3:setPositionY(posy)
    local mainCityLv = FunBuildController:call("getMainCityLv")
    self.ui.m_labelSpeak3:setVisible(mainCityLv < 15)
    
    if speakIndex == speak_index_heart_is_full then 
        self.ui.m_goBtn:setVisible(true)        
    end
    if speakIndex ~= speak_index_def1 and speakIndex ~= speak_index_def2 then 
        self.needStay = self.needStay + 1 --执行动作后说的话必须停留
    end

    self.ui.m_speakMainNode:setVisible(false)
    self.ui.m_speakMainNode:setScale(0.1)
    local show = cc.Show:create()
    local sc1 = cc.ScaleTo:create(0.3, 1.05)
    local delayTime = cc.DelayTime:create(0.1)
    local sc2 = cc.ScaleTo:create(0.1, 1.0)
    self.ui.m_speakMainNode:runAction(cc.Sequence:create(show,sc1, delayTime, sc2))
end

function integrateCreatorHeroCell:addParticle2( bAdd )
    self.ui.m_boxParNode:removeAllChildren()
    self.ui.m_boxParNodeTop:removeAllChildren()
    if not bAdd then 
        return 
    end
    local particles={bottom={"richangfulibaoxiang3fx1", "richangfulibaoxiang3fx2"}, top={"richangfulibaoxiang3_star","richangfulibaoxiang3fx4"}}
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
    for k,v in pairs(particles) do
        if k == "bottom" then 
            for kb, vb in pairs(v) do
                local particle = ParticleController:call("createParticleForLua", rootPath..vb..".plist")
                if particle then 
                    self.ui.m_boxParNode:addChild(particle)
                end
            end
        elseif k == "top" then 
            for kt, vt in pairs(v) do
                local particle = ParticleController:call("createParticleForLua", rootPath..vt..".plist")
                if particle then 
                    self.ui.m_boxParNodeTop:addChild(particle)
                end
            end
        end 
    end
    self.ui.m_boxParNode:setScale(0.5)
end

function integrateCreatorHeroCell:addParticle( bAdd )
    self.ui.m_boxParNode:removeAllChildren()
    if not bAdd then 
        return 
    end
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        particle:setContentSize(cc.size(1000, 1000))
        self.ui.m_boxParNode:addChild(particle)
    end
    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setContentSize(cc.size(1000, 1000))
    particle2:setPositionType(1)
    self.ui.m_boxParNode:addChild(particle2)
    self.ui.m_boxParNode:setScale(0.6)
end

function integrateCreatorHeroCell:updateView()
    if not self.actCtrl then 
        return
    end
    self:startSpeak(true)
    self:updatePro()
    if self.boxSpr then 
        local hasReward = tonumber(self.actCtrl.rewardNum) > 0
        self:addParticle2(hasReward)
        local isMax = tonumber(self.actCtrl.curLv) >= self.actCtrl.maxLv 
        CCCommonUtilsForLua:call("setSpriteGray", self.boxSpr, (not hasReward) and (not isMax) )
    end
end

function integrateCreatorHeroCell:refreshRewardList(ref)
    if not self.tblWaitReward or #self.tblWaitReward == 0 then 
        -- dump("ignore waitting reward+++")
        return
    end
    if not ref then
        return
    end
    local rwdId = ref:getCString()
    if rwdId == "" then
        return
    end
    -- dump(rwdId, "refreshRewardList rwdId+++")
    -- dump(self.tblWaitReward, "refreshRewardList tblWaitReward+++",10)
    local tblTmp = {}
    for k,v in pairs(self.tblWaitReward) do 
        if v ~= rwdId then 
            tblTmp[#tblTmp+1] = v
        end
    end
    -- dump(tblTmp, "refreshRewardList tblTmp+++",10)
    self.tblWaitReward = tblTmp
    if #tblTmp == 0 then 
        self:showRewards()
    end
end

function integrateCreatorHeroCell:onEnter()
    registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function integrateCreatorHeroCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    self:startSpeak(false)
end

function integrateCreatorHeroCell:onGoBtnClick()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < ImperialSceneLuaManager.getInstance().heroSceneOpenMinLevel then
        -- 180195=需要主城{0}级才能解锁英雄殿堂
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("180195", tostring(ImperialSceneLuaManager.getInstance().heroSceneOpenMinLevel)))
    else
        local CreatorHeroDataController = require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance()
        if CreatorHeroDataController:isCanGuideInView("Hero") then 
            cc.UserDefault:getInstance():setStringForKey("need.guide.hero.id", tostring(creator_hero_id))
            require("game.manual.ManualManager"):gotoSystem("10",nil)
            CreatorHeroDataController:setHasGuidedInView("Hero")
            cc.UserDefault:getInstance():setStringForKey("need.guide.hero.id", tostring(""))
        else
            cc.UserDefault:getInstance():setStringForKey("need.guide.hero.id", tostring(""))
            require("game.manual.ManualManager"):gotoSystem("10",nil)
        end
    end
end

return integrateCreatorHeroCell