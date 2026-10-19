"""Combine existing private context and recalled alternatives at one port.

This is an integration connection, NOT a new human affect, attention,
motivation or deliberation model. It installs no chooser, reward, activity
priority, recall/encoding schedule, recipe, emotional score or coefficients.
The existing context candidate and its declared limitations remain intact.
"""
from individual_control import MindView
from personal_context import PersonalContext, load_context_inputs
from remembered_outcomes import CurrentRecalledOutcomes


class IndividualRecollectionConnection:
    """One person's current context and recalled alternatives, kept distinct.

    Only the existing known-source load representations enter this context
    adapter. A recalled sequence is available for consideration but is not
    relabelled as a present body sensation or feeling. Missing modalities
    and production interpretation remain missing, not neutral or fabricated.

    The supplied chooser is still a trusted Python integration callback;
    arbitrary retention, captured outside state and semantic fabrication
    are not sandboxed. Diagnostic fixture commands are not autonomous people.
    """
    def __init__(self, person, *, profile, initial_context, chooser):
        if type(person) is not int or not callable(getattr(chooser, "choose", None)):
            raise ValueError("An individual and explicit chooser are required")
        self.person = person
        self.context = PersonalContext(person, profile=profile, initial_context=initial_context)
        self.chooser = chooser

    def private_components(self):
        return self.context, self.chooser

    def choose(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError("Only this individual's current private input is accepted")
        # Validate recall and interpretation before committing context, so a
        # malformed second channel cannot leave a partial first-channel update.
        alternatives = CurrentRecalledOutcomes(view)
        inputs = load_context_inputs(view)
        self.context.receive(view, inputs)
        return self.chooser.choose(view, self.context.current, alternatives)
