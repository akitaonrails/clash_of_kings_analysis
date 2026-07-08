local helpApi = myRequire("game.anniversary3.anniversary3help")
--任务cell
local Anniversary3Task = class("Anniversary3Task", function (  )
	return cc.TableViewCell:create()
	end)

function Anniversary3Task:ctor( taskData,father,isActive) 
	
	self.father = father
	self.cakeState="no"   -- no不是蛋糕 get 未领取 already_get 已经领取 
	self:setData(taskData ,isActive)
	
end
--子任务 {  ["isMain"]=false,["task_data"]= vChildData, ["xml"]=xmlData[ vChildData.task_id ] } 
--主任务 {["isMain"]=true,["task_data"]= vMainTaskData.master_task_id, ["xml"]}
--{
--       "task_id":878789898
--       "task_score":4
--       "task_score_max":20
--     }
function Anniversary3Task:setData( taskData ,isActive)

	self.taskData = taskData

	self:removeChildByTag(11)
	local proxy = cc.CCBProxy:create()
	local ccbiUrl=nil
	if( taskData.isMain ) then
		  ccbiUrl = "ActivityThreeYearCell"
	else
		  ccbiUrl = "ActivityThreeYearLabelCell"
	end

	local node = CCBReaderLoad(ccbiUrl, proxy, self)

	self:addChild(node,0,11)
	 
	if (taskData.isMain) then
		self:setupMainTask(taskData)
	else
		self:setupChildTask(taskData)
		if isActive == false then
			self.m_goButton:setEnabled(false)
		end
	end

	

end
 
 --设置主任务
function Anniversary3Task:setupMainTask( taskData )
	-- body

 	-- icon
	self.m_picNode:removeAllChildren()
	self.m_tipsId = taskData.xmlData.tips
	local picName = taskData.xmlData.icon
	if #picName == 0 then
		picName = "Allance_flay"
	end

	local spr = CCLoadSprite:call("createSprite", picName..".png")
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 160, true)
	self.m_picNode:addChild(spr)

	self.m_nameLabel:setString( getLang( taskData.xmlData.name ) )	
	-- self.m_desLabel:setString( getLang( taskData.xmlData.desc ) )	152569

	local dateLabel = IFHyperlinkText:call("create",getLang( taskData.xmlData.desc ),cc.size(440,0), false, false)
	local parent = self.m_desLabel:getParent()
	parent:addChild(dateLabel)
	local x , y = self.m_desLabel:getPosition()
	dateLabel:setPosition(cc.p(x,y))
	dateLabel:setAnchorPoint(cc.p(0,1))
end



-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -     "cake"      = "0"
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -     "isMain"    = false
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -     "task_data" = {
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -         "task_id"        = "9055572"
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -         "task_score"     = "0"
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -         "task_score_max" = "10"
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -     }
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -     "xmlData" = {
-- [11:09:36.171][1046e1c0][CRI](LUA) $$$ -         "button_dlg" = "122036"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -         "desc"       = "122040"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -         "id"         = "9055572"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -         "gotype"       = "0"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -         "master"     = "2"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -         "parent"     = "9055571"
-- [11:09:36.172][1046e1c0][CRI](LUA) $$$ -     }
--设置子任务
function Anniversary3Task:setupChildTask( taskData )
	-- body
	 
	local  netTaskData = taskData.task_data
	self.m_desLabel1:setString( getLang( taskData.xmlData.desc ) )
	self.m_desLabel2:setString( netTaskData.task_score .."/"..netTaskData.task_score_max )
	if tonumber(netTaskData.task_score) >= tonumber(netTaskData.task_score_max) then 
		self.m_goButton:setEnabled(false)
	end
	dump(taskData,"Anniversary3Task:setupChildTask")

	--蛋糕 special是否是蛋糕子任务
	if taskData.xmlData.special =="1" then
		if taskData.cake=="1" then
			self.cakeState="already_get" --已经领取
		else
			self.cakeState="get"   --可以领取
		end

		MyPrint("XYLUA:CakeState ", self.cakeState)
	end

	local strBtn = ""
	--非蛋糕显示配置里的 蛋糕显示已领取或者未领取
	if self.cakeState == "no" then 
	   strBtn =getLang( taskData.xmlData.button_dlg )
	elseif self.cakeState == "get" then
		strBtn=getLang("164234") --领取
	else
		strBtn=getLang("164236")  --已领取
		self.m_goButton:setEnabled(false)
	end

	self.m_goButton:setTitleForState(strBtn,cc.CONTROL_STATE_NORMAL)
	self.m_goButton:setTitleForState(strBtn,cc.CONTROL_STATE_SELECTED)
	self.m_goButton:setTitleForState(strBtn,cc.CONTROL_STATE_DISABLED)


end

function Anniversary3Task:onClickTipBtn()
	YesNoDialog:show(getLang(self.m_tipsId))
end

--按钮响应，除了蛋糕需要特殊处理，都是跳转操作
function Anniversary3Task:onGoButtonClick()
	if self.cakeState == "no" then   --跳转到gotype字段的变量
		helpApi.jumpTo(self.taskData.xmlData.gotype,self.taskData.xmlData.go )
		self.father:call("closeSelf")
	elseif self.cakeState == "get" then --领取蛋糕 发送个消息,改下按钮状态

		-- 发送消息
		local xmlCakeItemId = self.taskData.xmlData.param
		 
		helpApi.Assert(xmlCakeItemId)
		myRequire("game.anniversary3.anniversary3cmd")("cmdAnniversary3Cake",xmlCakeItemId):send()

		local taskData = self.taskData
		local curScore = tonumber(taskData.task_data.task_score)
		local maxScore = tonumber(taskData.task_data.task_score_max)
		curScore = curScore+1

		taskData.task_data.task_score=tostring(curScore)
		if curScore >maxScore then
			--看到这行输出，呼叫服务端开发人员，任务数据传错了
			MyPrint("XYLUA:server Data error task_score" )
			self.taskData.task_data.task_score = taskData.task_data.task_score_max
		end
		taskData.cake="1"
		taskData.cakeState = "already_get"
		self:setupChildTask(taskData)
	end
end
--tabview_cell
return Anniversary3Task
