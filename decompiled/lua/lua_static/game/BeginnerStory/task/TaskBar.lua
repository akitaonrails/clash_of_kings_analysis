--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           任务板                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TaskBar = class("TaskBar", cc.Layer)

--[[********************************************************************************************
 * create -- 创建一个任务板                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar.create(iconSize, contentSize)
	local view = TaskBar.new()
    Drequire("game.BeginnerStory.task.TaskBar_ui"):create(view)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

--[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:initView(iconSize, contentSize)
    if not BeginnerStoryMgr:isInBeginnerStory() then 
        return false
    end

    self:setPosition(cc.p(contentSize.width / 2 -186 , -300))
    self:initConfig()
    self:refresh()
    registerScriptObserver(self, self.refresh, "Msg_Refresh_dy_NewGuide_StoryNum")
    registerScriptObserver(self, self.hide, "Msg_Hide_dy_NewGuide_Quest")
    registerScriptObserver(self, self.show, "Msg_Show_dy_NewGuide_Quest")

    LuaScriptGuideController:getInstance():addUI("NewGuide_Mission_INF_1", self.ui.m_pControlButton4)
    return true
end

--[[********************************************************************************************
 * initConfig -- 初始化配置                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:initConfig()
    self.config = luaXmlController:getGroupByKey("luaxml_new_guide_world_quest")
end

--[[********************************************************************************************
 * checkCurrentGuide -- 检测当前的引导数据                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:checkCurrentGuide()
    local v1 = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData("dy_NewGuide_StoryNum_1"))
    for _, value in pairs(self.config) do
        -- dump(value.para1)
        if tonumber(value.para1) == tonumber(v1) then 
            self.data = value
            self:setVisible( SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD )
            return
        end
    end
    self.data = nil
    self:setVisible( false )
end

function TaskBar:checkTimeLabel()
    if self.timing == true then return end

    local configData = BeginnerStoryMgr:getDataConfigByType("DragonAttackTime")[1]
    local v1 = tonumber(LuaScriptGuideController:getInstance().sys.dataPoolMgr:getData(configData.param))
    if v1 == nil then return end
    if tonumber(configData.value) <= tonumber(v1) then 
        --显示元素，开始计时器倒计时
        self.ui.m_labelBg:setVisible(true)
        self.ui.m_labelTime:setVisible(true)

        self.timing = true

        local uid = PlayerInfoController:getUid()
        local key = "beginnerTaskTargetTime" .. uid
        local targetTime = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
        if targetTime == 0 then
            self.m_leftTime = tonumber(configData.time)
            local targetTime = getTimeStamp() + self.m_leftTime
            cc.UserDefault:getInstance():setIntegerForKey(key, targetTime);
            cc.UserDefault:getInstance():flush()
        else
            self.m_leftTime = targetTime - getTimeStamp()
        end

        self.timingDialog = configData.dialog1
        self.timedDialog = configData.dialog2

        if self.m_leftTime > 0 then 
            self.ui.m_labelTime:setString(getLang(self.timingDialog,CC_SECTOA(self.m_leftTime)))
            self.entry = scheduleLuaScriptFunc(self, self.updateTimeLabel)
        else
            self.ui.m_labelTime:setString(getLang(self.timedDialog))
        end
    end
end

function TaskBar:updateTimeLabel()
    self.m_leftTime = self.m_leftTime - 1
    if self.m_leftTime > 0 then 
        self.ui.m_labelTime:setString(getLang(self.timingDialog,CC_SECTOA(self.m_leftTime)))
    else
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
            self.ui.m_labelTime:setString(getLang(self.timedDialog))
        end
    end
end

--[[********************************************************************************************
 * refresh -- 刷新                                                                              *
 *            当引导状态有变化时，调用次刷新即可，它会先检查符合条件的引导配置，然后更新视图                *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:refresh()
    self:checkCurrentGuide()
    self:checkTimeLabel()
    if self.data == nil then return end
    self.ui.m_des:setString( getLang(self.data.des) )
    --这里刷新一下头像图片 icon字段
    self.ui.m_pic:removeAllChildren()
    self.pic = CCLoadSprite:call("createSprite", self.data.icon)
	self.ui.m_pic:addChild(self.pic)
    if self.data.offset ~= nil then 
        local tbl = string.split(self.data.offset,";")
        self.pic:setPositionX(tonumber(tbl[1]))
        self.pic:setPositionY(tonumber(tbl[2]))
        self.pic:setScale(    tonumber(tbl[3]))
    end
end

--[[********************************************************************************************
 * OnClick -- 点击此板后，触发引导系统                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:OnClick()
    LuaScriptGuideController:getInstance():push(self.data.guide)
end

--[[********************************************************************************************
 * onSceneChanged -- 仅在大地图场景显示                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:onSceneChanged(sceneId)
    self:refresh()
    local rel = (sceneId == SCENE_ID_WORLD) and BeginnerStoryMgr:isInBeginnerStory()
    self:setVisible(rel)
end

--[[********************************************************************************************
 * onExit -- 退出时注销引导系统发出的消息监听                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TaskBar:onExit()
    unregisterScriptObserver(self, "Msg_Refresh_dy_NewGuide_StoryNum")
    unregisterScriptObserver(self, "Msg_Hide_dy_NewGuide_Quest")
    unregisterScriptObserver(self, "Msg_Show_dy_NewGuide_Quest")
end

function TaskBar:hide()
    self:setVisible(false)
end

function TaskBar:show()
    self:setVisible(true)
end

return TaskBar