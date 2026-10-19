"""Scoped owned context delivery; explicit chooser, no new decision policy.

The engine owns current-observation receipt and actual trace reinstatement.
This adapter never projects an episodic recollection a second time. Numerical
load/thermal coordinates are not feelings, comfort, values or action ranks.
"""
from individual_control import MindView
from personal_context import ContextInput, load_context_inputs
from working_memory import LOAD_SIGNAL_SPACE
from thermal_sensation import thermal_representation, thermal_representation_space
from personal_experience import _reference


class LearnedContextConnection:
    def __init__(self, person, *, associations, chooser, observation_space, thermal_site=None):
        from learned_trace_context import LearnedTraceContext
        if (type(person) is not int or type(associations) is not LearnedTraceContext
                or associations.person != person or not callable(getattr(chooser, 'choose', None))):
            raise ValueError('An owned association component and explicit chooser are required')
        _reference(observation_space)
        if observation_space == LOAD_SIGNAL_SPACE:
            if thermal_site is not None:
                raise ValueError('Load coordinates do not identify a thermal site')
        elif thermal_site is None or observation_space != thermal_representation_space(thermal_site):
            raise ValueError('Declare the supported load or exact local thermal coordinate')
        if associations.context.profile.input_dimensions != 1:
            raise ValueError('This scoped observation adapter requires its declared scalar projection')
        self.person, self.associations, self.chooser = person, associations, chooser
        self.observation_space, self.thermal_site = observation_space, thermal_site
        self._binding = (person, associations, chooser, observation_space, thermal_site)

    def check_binding(self, person, associations):
        owner, original, chooser, space, site = self._binding
        if (self.person != person or owner != person or self.associations is not associations
                or original is not associations or self.chooser is not chooser
                or self.observation_space != space or self.thermal_site != site):
            raise ValueError('The original individual context delivery connection changed')

    def private_components(self):
        return self.associations, self.chooser

    def observation_inputs(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError('Only this individual current input is accepted')
        if self.observation_space == LOAD_SIGNAL_SPACE:
            observations = MindView(view.person, tuple(message for message in view.messages
                if message.kind == 'observation'), view.current_action, view.paused)
            return load_context_inputs(observations)
        result = []
        for message in view.messages:
            content = message.content
            if (message.kind == 'observation' and type(content) is dict
                    and content.get('sensation') == 'local-thermal'
                    and content.get('site') == self.thermal_site):
                representation = thermal_representation(view, message.reference, site=self.thermal_site)
                result.append(ContextInput(message.reference, 'observation', representation.values))
        return tuple(result)

    def choose(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError('Only this individual current private view is accepted')
        # Receipt/reinstatement already belongs to the checked engine path.
        # Give only copied current context, never rows/keys/profile/history.
        return self.chooser.choose(view, self.associations.context.current)
